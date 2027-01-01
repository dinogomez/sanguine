// Colour: every light that reaches this spot, its soft shadow, the haze and the dust in between.
@group(2) @binding(0) var<storage, read> lights: array<Light>;
@group(2) @binding(1) var<storage, read> shadows: array<Shadow>;
@group(2) @binding(2) var<storage, read> tiles: array<vec4<u32>>;
@group(2) @binding(3) var atlas: texture_depth_2d;
@group(2) @binding(4) var shadow_smp: sampler_comparison;
@group(2) @binding(5) var dust: texture_3d<f32>;
@group(2) @binding(6) var smp: sampler;
@group(2) @binding(7) var corners: texture_2d<f32>;      // ambient occlusion, half size
@group(2) @binding(8) var far_map: texture_2d<f32>;      // metres to what is behind this pixel
struct Spark { at: vec4<f32>, size: vec4<f32>, color: vec4<f32>, k: vec4<f32> }
@group(2) @binding(9) var<storage, read> sparks: array<Spark>;

struct V { @invariant @builtin(position) at: vec4<f32>, @location(0) p: vec3<f32>, @location(1) n: vec3<f32>, @location(2) uv: vec2<f32>, @location(3) color: vec3<f32>, @location(4) @interpolate(flat) id: u32, @location(5) far: f32 }
@vertex fn lit_vs(@builtin(vertex_index) i: u32) -> V {
    let v = verts[i]; let p = vec3(v.px, v.py, v.pz);
    let c = at(i);
    return V(c, p, oct(v.n), vec2(v.u, v.v), vec3(unpack2x16unorm(v.rg), unpack2x16unorm(v.b_id).x), v.b_id >> 16u, c.w);
}
fn noise(p: vec2<f32>) -> f32 { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
// Soft where the thing that blocks is far from the floor, sharp where it touches.
fn shade(s: u32, p: vec3<f32>, n: vec3<f32>, slant: f32, px: vec2<f32>) -> f32 {
    let w = shadows[s];
    // k: size of a map pixel one metre away (or anywhere, for the sky), light's own width over map width, 1 for a lens and 0 for the sky, near
    let c0 = w.m * vec4(p, 1.0);
    let texel = w.k.x * mix(1.0, c0.w, w.k.z);
    let c = w.m * vec4(p + n * texel * (1.0 + 2.0 * slant), 1.0);
    if c.w <= 0.0 { return 1.0; }
    let q = c.xyz / c.w; let uv = vec2(q.x * 0.5 + 0.5, 0.5 - q.y * 0.5);
    if any(uv < vec2(0.0)) || any(uv > vec2(1.0)) || q.z > 1.0 { return 1.0; }
    let size = vec2<f32>(textureDimensions(atlas)); let px1 = 1.0 / (size * w.rect.zw);
    let lo = w.rect.xy + 1.5 / size; let hi = w.rect.xy + w.rect.zw - 1.5 / size;
    let z = q.z - 0.00002;
    if TAPS == 1u { return textureSampleCompareLevel(atlas, shadow_smp, clamp(w.rect.xy + uv * w.rect.zw, lo, hi), z); }
    let turn = noise(px) * 6.2831853; let ca = cos(turn); let sa = sin(turn);
    var soft = 1.3 * px1.x;
    if SEARCH > 0u {
    // look around for what blocks
    var block = 0.0; var found = 0.0;
    let reach = clamp(w.k.y * mix(4.0, 1.0 / c.w, w.k.z), 2.0 * px1.x, 14.0 * px1.x);
    for (var i = 0u; i < SEARCH; i++) {
        let r = sqrt((f32(i) + 0.5) / f32(SEARCH)); let a = f32(i) * 2.3999632 ; let o = vec2(cos(a), sin(a)) * r;
        let t = clamp(w.rect.xy + (uv + vec2(o.x * ca - o.y * sa, o.x * sa + o.y * ca) * reach) * w.rect.zw, lo, hi);
        let d = textureLoad(atlas, vec2<i32>(t * size), 0);
        if d < z { block += d; found += 1.0; }
    }
    if found == 0.0 { return 1.0; }
    let zb = block / found;
    // both depths back to metres from the light
    var gap = (z - zb) * w.k.w;
    if w.k.z > 0.5 { let a = w.k.w / (1.0 - zb); let b = w.k.w / (1.0 - z); gap = (b - a) / (a * b); }
    soft = clamp(w.k.y * gap, 1.3 * px1.x, 12.0 * px1.x);
    }
    var sum = 0.0;
    for (var i = 0u; i < TAPS; i++) {
        let r = sqrt((f32(i) + 0.5) / f32(TAPS)); let a = f32(i) * 2.3999632; let o = vec2(cos(a), sin(a)) * r;
        let t = clamp(w.rect.xy + (uv + vec2(o.x * ca - o.y * sa, o.x * sa + o.y * ca) * soft) * w.rect.zw, lo, hi);
        sum += textureSampleCompareLevel(atlas, shadow_smp, t, z);
    }
    return sum / f32(TAPS);
}
fn face(d: vec3<f32>) -> u32 {
    let a = abs(d);
    if a.x >= a.y && a.x >= a.z { return select(1u, 0u, d.x > 0.0); }
    if a.y >= a.z { return select(3u, 2u, d.y > 0.0); }
    return select(5u, 4u, d.z > 0.0);
}
fn light(l: Light, p: vec3<f32>, n: vec3<f32>, px: vec2<f32>) -> vec3<f32> {
    let kind = u32(l.color.w); // 0 all ways, 1 cone, 2 sky
    var d = -l.dir.xyz; var power = 1.0;
    if kind < 2u {
        let to = l.at.xyz - p; let d2 = dot(to, to); d = to / sqrt(d2);
        let f = d2 * l.at.w; let s = clamp(1.0 - f * f, 0.0, 1.0);
        power = s * s / max(d2, 0.01);
        if kind == 1u { let a = clamp(dot(-d, l.dir.xyz) * l.dir.w + l.cone.x, 0.0, 1.0); power *= a * a; }
    }
    let nl = dot(n, d);
    if power <= 0.0 || nl <= 0.0 { return vec3(0.0); }
    if l.cone.y >= 0.0 {
        var s = u32(l.cone.y);
        if kind == 0u { s += face(p - l.at.xyz); }
        if kind == 2u { let c = shadows[s].m * vec4(p, 1.0); if any(abs(c.xy) > vec2(0.97)) { s += 1u; } }
        power *= shade(s, p, n, 1.0 - nl, px);
    }
    return l.color.rgb * power * nl / PI;
}
fn tile_of(px: vec2<f32>, far: f32) -> u32 {
    let z = u32(clamp(log2(far) / log2(200.0) * f32(TILES.z), 0.0, f32(TILES.z) - 1.0));
    let xy = min(vec2<u32>(px * frame.size.zw * vec2<f32>(TILES.xy)), TILES.xy - 1u);
    return xy.x + TILES.x * (xy.y + TILES.y * z);
}
fn lit(p: vec3<f32>, n: vec3<f32>, px: vec2<f32>, far: f32) -> vec3<f32> {
    var sum = vec3(0.0); let t = tiles[tile_of(px, far)];
    for (var w = 0u; w < 4u; w++) { var b = t[w]; while b != 0u { let i = firstTrailingBit(b); b &= b - 1u; sum += light(lights[w * 32u + i], p, n, px); } }
    return sum;
}
fn hazed(c: vec3<f32>, p: vec3<f32>, px: vec2<f32>, far: f32) -> vec3<f32> {
    let h = clamp((distance(p, frame.eye.xyz) - frame.fog.w) / (frame.air.x - frame.fog.w), 0.0, 1.0);
    return dusty(mix(c, frame.fog.rgb, h), px, far);
}
fn dusty(c: vec3<f32>, px: vec2<f32>, far: f32) -> vec3<f32> {
    if frame.air.y <= 0.0 { return c; }
    let z = (far - frame.air.z) / (frame.air.w - frame.air.z);
    if z <= 0.0 { return c; }
    let d = textureSampleLevel(dust, smp, vec3(px * frame.size.zw, min(z, 1.0) - 0.5 / SLICES), 0.0);
    return c * d.a + d.rgb;
}
fn surface(i: V, front: bool) -> vec4<f32> {
    let m = mats[i.id & 1023u]; let body = bodies[i.id >> 10u];
    let t = textureSample(textures[m.tex], tex_smp, i.uv);
    let base = mix(t.rgb * m.base.rgb * i.color, body.rgb, body.w);
    let n = normalize(i.n) * select(-1.0, 1.0, front);
    let far = i.far; let px = i.at.xy;
    var ao = 1.0; if TURNS > 0u { ao = select(textureSampleLevel(corners, smp, px * frame.size.zw, 0.0).r, 1.0, frame.box_max.w > 0.0); }
    // light from everywhere gives way in corners. A little of that shows in direct light too
    var c = base * (frame.ambient.rgb * ao + lit(i.p, n, px, far) * mix(0.55, 1.0, ao)) * frame.ambient.w + m.glow.rgb * t.rgb;
    return vec4(hazed(c, i.p, px, far), t.a * m.base.a);
}
@fragment fn lit_fs(i: V, @builtin(front_facing) front: bool) -> @location(0) vec4<f32> { return vec4(surface(i, front).rgb, 1.0); }
// with no depth drawn before: holes are cut plainly
@fragment fn cut_fs(i: V, @builtin(front_facing) front: bool) -> @location(0) vec4<f32> { let c = surface(i, front); if c.a < mats[i.id & 1023u].cut { discard; } return vec4(c.rgb, 1.0); }
// the room as the water shows it: nothing from under the surface, holes cut plainly
@fragment fn mirror_fs(i: V, @builtin(front_facing) front: bool) -> @location(0) vec4<f32> { let c = surface(i, front); if i.p.y < frame.lens.w || c.a < mats[i.id & 1023u].cut { discard; } return vec4(c.rgb, 1.0); }
@fragment fn thin_fs(i: V, @builtin(front_facing) front: bool) -> @location(0) vec4<f32> { return surface(i, front); }

// what shows where there is nothing: haze, with the light shafts in front of it
@vertex fn back_vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> { return vec4(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 0.0, 1.0); }
@fragment fn back_fs(@builtin(position) p: vec4<f32>) -> @location(0) vec4<f32> { return vec4(dusty(frame.fog.rgb, p.xy, 1000.0), 1.0); }

// flames, sparks, motes, glows, mist and magic: cards that face the camera and fade where they meet something solid
struct S { @builtin(position) at: vec4<f32>, @location(0) uv: vec2<f32>, @location(1) @interpolate(flat) i: u32, @location(2) far: f32 }
@vertex fn spark_vs(@builtin(vertex_index) v: u32, @builtin(instance_index) i: u32) -> S {
    let s = sparks[i];
    var q = array<vec2<f32>, 6>(vec2(-0.5, -0.5), vec2(0.5, -0.5), vec2(0.5, 0.5), vec2(-0.5, -0.5), vec2(0.5, 0.5), vec2(-0.5, 0.5));
    let o = q[v]; let a = s.size.z; let r = vec2(o.x * s.size.x * cos(a) - o.y * s.size.y * sin(a), o.x * s.size.x * sin(a) + o.y * s.size.y * cos(a));
    let right = vec3(frame.view[0].x, frame.view[1].x, frame.view[2].x); var up = vec3(frame.view[0].y, frame.view[1].y, frame.view[2].y);
    var p = s.at.xyz + right * r.x + up * r.y;
    if s.size.w == 1.0 { p = s.at.xyz + normalize(vec3(right.x, 0.0, right.z)) * r.x + vec3(0.0, r.y, 0.0); } // stands upright
    if s.size.w == 2.0 { p = s.at.xyz + vec3(r.x, 0.0, r.y) * select(1.0, 0.0, frame.box_max.w > 0.0); } // lies on the floor, the mirror has none
    let at = frame.view_proj * vec4(p, 1.0);
    return S(at, vec2(o.x + 0.5, 0.5 - o.y), i, at.w);
}
// Shapes drawn by sums: a sweeping crescent (6), a forked bolt (7), a cut crystal (8), a shaft of light (9) and a circle of
// rings and squares (10). Of a plain ring (3) k.y is how fine it is. Here it is how far the crescent has swept, 0 to 1, and at.w a seed for the bolt and the shaft.
fn drawn(s: Spark, uv: vec2<f32>, shape: u32) -> vec4<f32> {
    var c = s.color; let p = vec2(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0); let g = s.k.y; let seed = s.at.w; let t = frame.eye.w;
    let most = vec3(max(c.r, max(c.g, c.b)));
    if shape == 6u {
        let a = atan2(p.y, p.x) / 2.1; let head = mix(-1.1, 1.1, smoothstep(0.0, 0.45, g)); let tail = mix(-1.3, 1.1, smoothstep(0.1, 1.0, g));
        if a > head || a < tail || abs(a) >= 1.0 { return vec4(0.0); }
        let along = (a - tail) / max(head - tail, 0.001); let wide = 0.34 * sqrt(1.0 - a * a) * (0.3 + 0.7 * along);
        let d = (0.96 - length(p)) / max(wide, 0.001);
        if d < 0.0 || d > 1.0 { return vec4(0.0); }
        let worn = 0.6 + 0.4 * rough(vec2(length(p) * 26.0, a * 3.0 + seed));
        let hot = pow(1.0 - d, 5.0) * along;
        return vec4(mix(c.rgb, most, hot), c.a * smoothstep(0.0, 0.07, d) * pow(max(1.0 - d, 0.0), 1.1) * worn * (0.15 + 0.85 * along) * smoothstep(0.0, 0.1, head - a) * (1.0 - g * g));
    }
    if shape == 7u {
        var a = 0.0; var hot = 0.0;
        for (var k = 0u; k < 3u; k++) {
            let n = seed + f32(k) * 7.7; let from_ = f32(k) * 0.24; let y = uv.y - from_;
            if y < 0.0 { continue; }
            let reach = select(1.0 - smoothstep(0.25, 0.45, y), 1.0, k == 0u);
            let base = (rough(vec2(uv.y * 5.0, seed)) - 0.5) * 1.1 + (rough(vec2(uv.y * 19.0, seed + 3.0)) - 0.5) * 0.3;
            let side = select((rough(vec2(y * 9.0, n)) - 0.5) * 0.5 + y * select(-1.3, 1.3, k == 1u), 0.0, k == 0u);
            let d = abs(p.x - (base + side) * (1.0 - pow(uv.y, 5.0)));
            let w = select(0.018, 0.034, k == 0u);
            hot = max(hot, smoothstep(w, w * 0.3, d) * reach); a = max(a, (w * 0.5 / (d + w) ) * reach);
        }
        let edge = smoothstep(1.0, 0.6, abs(p.x));
        return vec4(mix(c.rgb, most * 1.6, hot), c.a * clamp(a * a * 1.2 + hot, 0.0, 1.0) * edge);
    }
    if shape == 8u {
        let wide = select((1.0 - uv.y) / 0.16, uv.y / 0.84, uv.y < 0.84); let x = p.x / max(wide, 0.001);
        if abs(x) >= 1.0 { return vec4(0.0); }
        let ridge = 0.25 * sin(uv.y * 9.0 + seed); let side = select(0.42, 1.0, x < ridge);
        let line = smoothstep(0.12, 0.0, abs(x - ridge)) + smoothstep(0.78, 1.0, abs(x));
        return vec4(c.rgb * (side + line * 1.4), c.a * smoothstep(1.0, 0.9, abs(x)));
    }
    if shape == 9u {
        let soft = pow(max(1.0 - abs(p.x), 0.0), 2.2); let worn = 0.45 + 0.55 * rough(vec2(p.x * 7.0 + seed, uv.y * 1.3 + t * 1.6)) + 0.35 * rough(vec2(p.x * 19.0 + seed, uv.y * 0.9 + t * 2.3));
        return vec4(mix(c.rgb, most, pow(soft, 4.0) * 0.5), c.a * soft * worn * smoothstep(0.0, 0.5, uv.y) * smoothstep(1.0, 0.93, uv.y));
    }
    let r = length(p); let a = atan2(p.y, p.x); var k = 0.0; let w = 0.014;
    for (var i = 0u; i < 4u; i++) { k = max(k, smoothstep(w, w * 0.3, abs(r - array<f32, 4>(0.97, 0.92, 0.72, 0.34)[i]))); }
    let cell = floor(a * 48.0 / 6.2831853); let band = fract(a * 48.0 / 6.2831853);
    if r > 0.755 && r < 0.885 { k = max(k, 0.8 * step(0.45, hash2(vec2(cell + seed, floor((r - 0.755) * 38.0)))) * step(0.18, band) * step(band, 0.82)); }
    for (var i = 0u; i < 2u; i++) {
        let b = f32(i) * 0.7853982; let q = vec2(p.x * cos(b) - p.y * sin(b), p.x * sin(b) + p.y * cos(b));
        k = max(k, smoothstep(w, w * 0.3, abs(max(abs(q.x), abs(q.y)) - 0.509)) * step(r, 0.72));
    }
    return vec4(c.rgb, c.a * (k + 0.05 * smoothstep(1.0, 0.0, r)));
}
@fragment fn spark_fs(i: S) -> @location(0) vec4<f32> {
    let s = sparks[i.i]; let far = i.far; let px = i.at.xy;
    var c = s.color; let shape = u32(s.k.x); let r = length(i.uv - 0.5) * 2.0;
    // k: shape (0 dot, 1 flame sheet, 2 bank of mist, 3 ring, 4 and 5 water, 6 to 10 see drawn, 11 a flame that thins out at its foot), sharpness or frame, 1 covers and 0 glows, metres it fades over
    if shape == 0u { c.a *= pow(max(1.0 - r, 0.0), s.k.y); }
    if shape == 1u || shape == 11u {
        // two frames at once, so the flame flows
        let f = floor(s.k.y); let g = f + 1.0; let t = u32(s.at.w);
        let a = textureSampleGrad(textures[t], smp, (i.uv * 0.236 + 0.007 + vec2(f % 4.0, floor(f / 4.0) % 4.0) * 0.25), dpdx(i.uv) * 0.236, dpdy(i.uv) * 0.236);
        let b = textureSampleGrad(textures[t], smp, (i.uv * 0.236 + 0.007 + vec2(g % 4.0, floor(g / 4.0) % 4.0) * 0.25), dpdx(i.uv) * 0.236, dpdy(i.uv) * 0.236);
        c *= mix(a, b, fract(s.k.y));
        if shape == 11u { c *= smoothstep(1.0, 0.62, i.uv.y); }
    }
    if shape == 2u { let y = 1.0 - abs(i.uv.y * 2.0 - 1.0); c.a *= y * y * (3.0 - 2.0 * y) * min(1.0 - abs(i.uv.x * 2.0 - 1.0), 0.35) / 0.35; }
    if shape == 3u { let w = 0.4 / s.k.y; let k = max(1.0 - abs(r - 1.0 + w) / w, 0.0); c.a *= k * k; }
    if shape == 4u || shape == 5u { c = falling(s, i.uv, far); }
    if shape >= 6u && shape < 11u { c = drawn(s, i.uv, shape); }
    if s.k.w > 0.0 && frame.box_max.w == 0.0 { c.a *= clamp((textureLoad(far_map, vec2<i32>(px), 0).r - far) / s.k.w, 0.0, 1.0); }
    // a bank of mist hides what is behind it, but not the lit dust in front of it
    if shape == 2u || shape == 4u || shape == 5u { c = vec4(dusty(c.rgb, px, far), c.a); }
    return vec4(c.rgb * c.a, c.a * s.k.z);
}
