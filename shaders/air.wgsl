// Three jobs on the graphics card's own time: who lights which part of the view, corners, and dust in the light.
@group(0) @binding(0) var<uniform> frame: Frame;
@group(0) @binding(1) var<storage, read> lights: array<Light>;
@group(0) @binding(2) var<storage, read> shadows: array<Shadow>;
@group(0) @binding(3) var atlas: texture_depth_2d;
@group(0) @binding(4) var shadow_smp: sampler_comparison;
@group(0) @binding(5) var<storage, read_write> tiles: array<vec4<u32>>;
@group(0) @binding(6) var dust: texture_storage_3d<rgba16float, write>;

@compute @workgroup_size(4, 4, 4)
fn sort(@builtin(global_invocation_id) id: vec3<u32>) {
    if any(id >= TILES) { return; }
    let near = pow(200.0, f32(id.z) / f32(TILES.z)); let far = select(pow(200.0, f32(id.z + 1u) / f32(TILES.z)), 1000.0, id.z + 1u == TILES.z);
    let a = (vec2<f32>(id.xy) / vec2<f32>(TILES.xy) * 2.0 - 1.0) * vec2(1.0, -1.0) * frame.lens.xy;
    let b = (vec2<f32>(id.xy + 1u) / vec2<f32>(TILES.xy) * 2.0 - 1.0) * vec2(1.0, -1.0) * frame.lens.xy;
    let n0 = select(near, 0.0, id.z == 0u);
    let lo = vec3(min(min(a, b) * n0, min(a, b) * far), -far); let hi = vec3(max(max(a, b) * n0, max(a, b) * far), -n0);
    var bits = vec4<u32>(0u);
    for (var i = 0u; i < u32(frame.box_min.w); i++) {
        let l = lights[i]; var hit = l.color.w > 1.5;
        if !hit {
            let c = (frame.view * vec4(l.at.xyz, 1.0)).xyz; let q = clamp(c, lo, hi) - c; let r2 = 1.0 / l.at.w;
            hit = dot(q, q) < r2;
            if hit && l.color.w > 0.5 {
                // a narrow cone misses most of its own sphere
                let m = (lo + hi) * 0.5; let rad = length(hi - lo) * 0.5; let v = m - c; let d = (frame.view * vec4(l.dir.xyz, 0.0)).xyz;
                let along = dot(v, d); let cosa = l.cone.w; let sina = sqrt(1.0 - cosa * cosa);
                hit = cosa * sqrt(max(dot(v, v) - along * along, 0.0)) - along * sina < rad && along > -rad;
            }
        }
        if hit { let b = 1u << (i % 32u); bits |= select(vec4<u32>(0u), vec4(b), vec4(i / 32u) == vec4(0u, 1u, 2u, 3u)); } // Direct3D's compiler cannot write to bits[i / 32u]
    }
    tiles[id.x + TILES.x * (id.y + TILES.y * id.z)] = bits;
}
fn open(s: u32, p: vec3<f32>) -> f32 {
    let w = shadows[s]; let c = w.m * vec4(p, 1.0); if c.w <= 0.0 { return 1.0; }
    let q = c.xyz / c.w; let uv = vec2(q.x * 0.5 + 0.5, 0.5 - q.y * 0.5);
    if any(uv < vec2(0.0)) || any(uv > vec2(1.0)) { return 1.0; }
    return textureSampleCompareLevel(atlas, shadow_smp, w.rect.xy + uv * w.rect.zw, q.z - 0.0001);
}
fn face(d: vec3<f32>) -> u32 {
    let a = abs(d);
    if a.x >= a.y && a.x >= a.z { return select(1u, 0u, d.x > 0.0); }
    if a.y >= a.z { return select(3u, 2u, d.y > 0.0); }
    return select(5u, 4u, d.z > 0.0);
}
// One column of the view at a time, front to back: how much light the dust adds, and how much it hides.
@compute @workgroup_size(8, 8)
fn air(@builtin(global_invocation_id) id: vec3<u32>) {
    let size = textureDimensions(dust); if any(id.xy >= size.xy) { return; }
    let uv = (vec2<f32>(id.xy) + 0.5) / vec2<f32>(size.xy);
    let ray_v = vec3((uv * 2.0 - 1.0) * vec2(1.0, -1.0) * frame.lens.xy, -1.0);
    let ray = transpose(mat3x3(frame.view[0].xyz, frame.view[1].xyz, frame.view[2].xyz)) * ray_v;
    let step = (frame.air.w - frame.air.z) / f32(size.z); let len = step * length(ray); let dir = normalize(ray);
    var got = vec3(0.0); var left = 1.0;
    for (var z = 0u; z < size.z; z++) {
        var add = vec3(0.0); var thick = 0.0;
        for (var half = 0u; half < HALVES; half++) {
            let p = frame.eye.xyz + ray * (frame.air.z + (f32(z) + (f32(half) + 0.5) / f32(HALVES)) * step);
            if any(p < frame.box_min.xyz) || any(p > frame.box_max.xyz) { continue; }
            // slow, wide banks: dust is never spread evenly
            let b = 1.0 + 0.28 * sin(p.x * 0.35 + frame.eye.w * 0.11) * sin(p.y * 0.5 - frame.eye.w * 0.07 + p.z * 0.3);
            thick += b / f32(HALVES);
            for (var i = 0u; i < u32(frame.box_min.w); i++) {
                let l = lights[i]; if l.cone.z <= 0.0 { continue; }
                let to = l.at.xyz - p; let d2 = dot(to, to); let d = to / sqrt(d2);
                let f = d2 * l.at.w; let s = clamp(1.0 - f * f, 0.0, 1.0); var power = s * s / max(d2, 0.3);
                if l.color.w > 0.5 { let a = clamp(dot(-d, l.dir.xyz) * l.dir.w + l.cone.x, 0.0, 1.0); power *= a * a; }
                if power <= 0.0 { continue; }
                if l.cone.y >= 0.0 { var sh = u32(l.cone.y); if l.color.w < 0.5 { sh += face(-to); } power *= open(sh, p); }
                let g = 0.25; let c = dot(d, dir); let phase = (1.0 - g * g) / (4.0 * PI * pow(1.0 + g * g - 2.0 * g * c, 1.5));
                add += b / f32(HALVES) * l.color.rgb * power * phase * l.cone.z;
            }
        }
        let keep = exp(-thick * frame.air.y * 0.62 * len);
        got += left * add * frame.ambient.w * frame.air.y * 0.5 * len;
        left *= keep;
        textureStore(dust, vec3<i32>(vec3(id.xy, z)), vec4(got, left));
    }
}
