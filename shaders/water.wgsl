// Dark still water, carried over from the arena viewer: a second view from under the surface is the mirror, ripples bend it.
struct Pool {
    k: vec4<f32>,                  // number of the foam picture, height of ripples, strength of the mirror, how clear the shallows are
    deep: vec4<f32>,
    body: vec4<f32>,
    haze: vec4<f32>,               // what far water melts into
    rings: array<vec4<f32>, 12>,   // x, z, size, strength: 8 who stand in it, then 4 streams that land in it
    hits: array<vec4<f32>, 4>,     // blows on the water: x, z, seconds since, strength
    lamp: array<vec4<f32>, 4>,     // what lights the foam, w: power
    glow: array<vec4<f32>, 4>,
}
@group(3) @binding(0) var<uniform> pool: Pool;
@group(3) @binding(1) var mirror: texture_2d<f32>;
fn hash2(p: vec2<f32>) -> f32 { var q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// value noise with its slope
fn wave(p: vec2<f32>) -> vec3<f32> {
    let i = floor(p); let f = fract(p);
    let u = f * f * (3.0 - 2.0 * f); let d = 6.0 * f * (1.0 - f);
    let a = hash2(i); let b = hash2(i + vec2(1.0, 0.0)); let c = hash2(i + vec2(0.0, 1.0)); let e = hash2(i + vec2(1.0, 1.0));
    return vec3(a + (b - a) * u.x + (c - a) * u.y + (a - b - c + e) * u.x * u.y, d * (vec2(b - a, c - a) + (a - b - c + e) * u.yx));
}
@fragment fn water_fs(i0: V) -> @location(0) vec4<f32> {
    let t = frame.eye.w;
    let p = i0.p.xz;
    let eye = frame.eye.xyz - i0.p;
    let px = dpdx(p); let py = dpdy(p);
    let far = length(eye);
    let v = eye / far;
    let m = pow(textureSample(textures[mats[i0.id & 1023u].tex], tex_smp, i0.uv).rg, vec2(1.0 / 2.2));
    let depth = m.x;
    let shore = m.y * 2.0;

    // slope of the surface: slow swell, small ripples, rings. Small ones fade with distance, or they flicker
    let calm = clamp(1.3 - far / 70.0, 0.15, 1.0);
    var s = wave(p * vec2(0.55, 0.9) + vec2(t * 0.21, t * 0.13)).yz * 0.034;
    s += wave(p * vec2(0.9, 3.4) + vec2(-t * 0.42, t * 0.33)).yz * vec2(0.020, 0.036) * calm;
    s += wave(p * vec2(2.2, 9.5) + vec2(t * 0.7, -t * 0.9)).yz * vec2(0.010, 0.026) * calm * calm;
    var crest = 0.0;
    for (var i = 0u; i < 12u; i++) {
        let r = pool.rings[i];
        if r.w <= 0.0 { continue; }
        let d = p - r.xy; let l = length(d) + 0.001; let g = f32(i) * 2.39;
        if i < 8u && l - r.z * 1.35 > 1.6 { continue; } // too far for any of it, whatever the noise says
        let turn = d / l; let rough = wave(turn * 1.6 + vec2(g, t * 0.35)).x; let o = l - r.z * (0.72 + 0.5 * rough + 0.12 * sin(g * 3.0));
        if i < 8u { // someone standing in it
            if o > 1.6 { continue; }
            let a = r.w * smoothstep(-0.12, 0.05, o) * exp(-max(o, 0.0) * (2.2 + 1.6 * fract(g))) * smoothstep(0.22, 0.62, wave(turn * 2.3 + vec2(-g, l * 1.2 - t * 0.5)).x);
            let w = sin(o * (17.0 + 5.0 * fract(g * 1.7)) - t * (3.4 + fract(g)) + g);
            s += d / l * w * a * 0.24; crest = max(crest, a * smoothstep(0.25, 1.0, w) * 1.9);
        } else { // a stream landing
            let a = exp(-l * 0.24) * r.w;
            let q = l + 0.9 * wave(d * 0.9 + vec2(t * 0.3, 0.0)).x;
            let w = sin(q * 5.6 - t * 6.5);
            s += d / l * w * a * 0.12; crest = max(crest, a * smoothstep(0.55, 1.0, w) * smoothstep(0.30, 0.62, wave(d * vec2(0.8, 1.7) + 3.0).x) * 1.1);
        }
    }
    for (var i = 0u; i < 4u; i++) { // a blow runs outward and dies
        let h = pool.hits[i];
        if h.w <= 0.0 { continue; }
        let d = p - h.xy; let l = length(d) + 0.001; let o = l - h.z * 4.6;
        let a = h.w * exp(-abs(o) * 1.6) * exp(-h.z * 1.7);
        let w = sin(o * 7.0);
        s += d / l * w * a * 0.34; crest = max(crest, a * smoothstep(0.35, 1.0, w) * (0.7 + 0.9 * wave(d * 2.2).x) * 1.5);
    }
    s *= pool.k.y;

    // the mirror. Seen this flat, ripples pull it up and down much more than sideways
    let uv = i0.at.xy * frame.size.zw;
    let bend = vec2(s.x * 0.10, s.y * 0.62) * clamp(34.0 / far, 0.25, 1.4);
    let at = clamp(vec2(uv.x, 1.0 - uv.y) + bend, vec2(0.002), vec2(0.998));
    var ref_ = vec3(0.0);
    let step = vec2(0.0, 0.0105 * select(1.0, 2.24, LOOKS == 1));
    for (var i = -LOOKS; i <= LOOKS; i++) { ref_ += min(textureSampleLevel(mirror, smp, clamp(at + step * f32(i), vec2(0.002), vec2(0.998)), 0.0).rgb, vec3(6.0)) * (f32(LOOKS + 1) - abs(f32(i))) / f32((LOOKS + 1) * (LOOKS + 1)); }
    // flames are white hot to the eye, their mirror is dimmer and shows its colour
    ref_ = mix(ref_, ref_ * vec3(1.15, 0.66, 0.42), smoothstep(0.5, 2.2, ref_.r));
    let n = normalize(vec3(-s.x * 2.0, 1.0, -s.y * 2.0));
    let fres = pool.k.z * (0.07 + 0.93 * pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 4.4));

    // light on foam and silt
    var lit = vec3(0.020, 0.030, 0.034);
    for (var i = 0u; i < 4u; i++) {
        let l = pool.lamp[i];
        if l.w <= 0.0 { continue; }
        let d = l.xyz - i0.p; let q = dot(d, d);
        lit += pool.glow[i].rgb * l.w * (max(d.y, 0.3) / sqrt(q)) / (q + 1.0) * 1.1;
    }
    for (var i = 8u; i < 12u; i++) { let r = pool.rings[i]; if r.w > 0.0 { lit += vec3(0.17, 0.215, 0.225) * exp(-length(p - r.xy) * 0.30); } }

    // foam: a thin broken line against stone, lace around a stream, the tops of rings
    let f1 = textureSampleGrad(textures[u32(pool.k.x)], tex_smp, p * 0.31 + s * 0.6 + vec2(t * 0.012, -t * 0.008), px * 0.31, py * 0.31).r;
    let f2 = textureSampleGrad(textures[u32(pool.k.x)], tex_smp, p.yx * 0.53 - s * 0.5 + vec2(-t * 0.017, t * 0.011), px.yx * 0.53, py.yx * 0.53).r;
    let lace = f1 * 0.65 + f2 * 0.5;
    let line = smoothstep(0.10 + max(far - 40.0, 0.0) * 0.006, 0.01, shore + (lace - 0.45) * 0.16 + 0.03 * sin(t * 0.9 + p.x * 2.1)) * step_(0.004, shore);
    var white = line * 0.55 + crest * 0.42;
    for (var i = 8u; i < 12u; i++) { let r = pool.rings[i]; if r.w > 0.0 { let l = length((p - r.xy) * vec2(1.0, 1.25)); white = max(white, smoothstep(r.z * 3.4, r.z * 0.5, l + (0.5 - lace) * 2.2) * 0.9); } }
    white = clamp(white, 0.0, 1.0);

    // what the water itself hides
    let murk = mix(1.0 - pool.k.w, 1.0, smoothstep(0.0, 0.75, depth + 0.12 * wave(p * 0.4 + t * 0.03).x));
    let glint = smoothstep(0.74, 0.96, wave(p * vec2(1.7, 9.5) + s * 9.0 + vec2(t * 0.5, -t * 0.3)).x) * smoothstep(0.45, 0.75, wave(p * 0.35 + 4.0).x) * calm;
    var body = mix(pool.body.rgb * (0.4 + lit * 6.0), pool.deep.rgb, smoothstep(0.1, 0.9, depth));
    var a = 1.0 - (1.0 - murk) * (1.0 - fres);
    var c = body * murk * (1.0 - fres);
    c = mix(c, frame.fog.rgb, clamp((far - frame.fog.w) / (frame.air.x - frame.fog.w), 0.0, 1.0));
    c += ref_ * fres * mix(1.0, 0.62, smoothstep(0.4, 1.0, depth)) + glint * (lit * 0.8 + vec3(0.034, 0.044, 0.046));
    let away = smoothstep(50.0, 120.0, far) * pool.haze.a;
    c = mix(c, pool.haze.rgb * a * 0.66, away);
    c = mix(c, lit * 4.0, white * 0.8);
    a = mix(a, 1.0, white * 0.8);
    return vec4(dusty(c / max(a, 0.001), i0.at.xy, i0.far), a);
}
fn step_(a: f32, x: f32) -> f32 { return select(0.0, 1.0, x >= a); }
fn rough(p: vec2<f32>) -> f32 {
    let i = floor(p); let f = fract(p); let u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x), u.y);
}
fn cloud(p: vec2<f32>) -> f32 { return rough(p) * 0.5 + rough(p * 2.1 + 7.3) * 0.3 + rough(p * 4.3 + 1.9) * 0.2; }

// Falling water (shape 4) and the churn at its foot (5), made of torn sheets that stretch as they drop
fn falling(s: Spark, uv: vec2<f32>, far: f32) -> vec4<f32> {
    let t = frame.eye.w; let n = s.k.y * 17.31;
    let x = (uv.x - 0.5) * s.size.x;
    let y = (1.0 - uv.y) * s.size.y;
    var a = 0.0; var c = s.color.rgb;
    if s.k.x < 4.5 {
        // everything slides down together, thin threads faster than the sheets
        let v = y + t * (7.5 + s.k.y * 1.3);
        let sway = (cloud(vec2(n, v * 0.16)) - 0.5) * 0.55 + (rough(vec2(n + 3.0, v * 0.55)) - 0.5) * 0.22;
        let w = s.at.w * (0.34 + 0.40 * cloud(vec2(n + 9.0, v * 0.30)) + 0.16 * exp(-y * 0.35));
        let u = (x - sway) / w;
        let edge = 1.0 - smoothstep(0.35, 1.05, abs(u) + (rough(vec2(x * 5.0 + n, v * 1.1)) - 0.5) * 0.9);
        let sheet = smoothstep(0.40, 0.60, cloud(vec2(x * 2.6 + n, v * 0.42)));
        let thread = smoothstep(0.42, 0.86, rough(vec2((x - sway * 0.6) * 11.0 + n, v * 0.42)) * 0.65 + rough(vec2(x * 23.0 - n, v * 0.95)) * 0.45);
        a = edge * clamp(sheet * 0.42 + thread * 0.95 * (0.35 + 0.65 * sheet) + 0.03, 0.0, 1.0) * (0.45 + 0.55 * smoothstep(0.25, 0.45, rough(vec2(x * 1.3 - n, v * 0.7))));
        c *= 0.55 + 0.75 * thread + 0.35 * sheet;
        a *= mix(0.72, 1.0, smoothstep(0.0, 6.0, abs(y - 3.0)));
    } else {
        // boiling mound: rises in the middle, rolls outward
        let q = vec2(x * 1.5 - sign(x) * t * 0.9, y * 1.4 - t * 2.3);
        let b = cloud(q + n);
        let h = (0.42 + 0.95 * exp(-x * x / (s.at.w * s.at.w * 0.55))) * (0.45 + 1.05 * cloud(vec2(x * 1.7 + n, t * 2.1)));
        let body = 1.0 - smoothstep(0.35, 1.0, y / h + (b - 0.5) * 0.9);
        let side = 1.0 - smoothstep(0.45, 1.0, abs(x) / (s.size.x * 0.5) + (rough(vec2(y * 3.0, t * 1.3 + n)) - 0.5) * 0.3);
        let grit = rough(vec2(x * 15.0, y * 13.0 - t * 9.0) + n);
        a = body * side * (0.35 + 0.5 * b + 0.35 * smoothstep(0.55, 0.9, grit));
        c *= 0.55 + 0.7 * b + 0.3 * grit;
    }
    c = mix(c, frame.fog.rgb, clamp((far - frame.fog.w) / (frame.air.x - frame.fog.w), 0.0, 1.0));
    // the mirror carries only a faint copy, or a bright stripe would cut the battle in two
    return vec4(c, clamp(a * select(s.color.a, select(0.0, 0.34, s.k.x < 4.5 && s.k.y < 0.5), frame.box_max.w > 0.0), 0.0, 1.0));
}
