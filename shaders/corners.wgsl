// Darker corners and grounded feet, from the depth of the picture alone.
@group(0) @binding(0) var<uniform> frame: Frame;
@group(0) @binding(1) var depth: DepthPicture;
@group(0) @binding(2) var far_out: texture_storage_2d<r32float, write>;
@compute @workgroup_size(8, 8)
fn metres(@builtin(global_invocation_id) id: vec3<u32>) {
    if any(id.xy >= textureDimensions(depth)) { return; }
    textureStore(far_out, vec2<i32>(id.xy), vec4(frame.lens.z / max(textureLoad(depth, vec2<i32>(id.xy), 0), 1e-7), 0.0, 0.0, 0.0));
}
@group(1) @binding(0) var far_in: texture_2d<f32>;
@group(1) @binding(1) var raw: texture_2d<f32>;
@group(1) @binding(2) var out: texture_storage_2d<rgba8unorm, write>;
fn far(p: vec2<i32>) -> f32 { return textureLoad(far_in, clamp(p, vec2(0), vec2<i32>(textureDimensions(far_in)) - 1), 0).r; }
fn place(p: vec2<i32>) -> vec3<f32> { let z = far(p); return vec3(((vec2<f32>(p) + 0.5) * frame.size.zw * 2.0 - 1.0) * vec2(1.0, -1.0) * frame.lens.xy * z, -z); }
@compute @workgroup_size(8, 8)
fn corners(@builtin(global_invocation_id) id: vec3<u32>) {
    if any(id.xy >= textureDimensions(out)) { return; }
    let px = vec2<i32>(id.xy) * 2; let c = place(px);
    if c.z < -150.0 { textureStore(out, vec2<i32>(id.xy), vec4(1.0)); return; }
    let r = place(px + vec2(1, 0)) - c; let l = c - place(px - vec2(1, 0)); let d = place(px + vec2(0, 1)) - c; let u = c - place(px - vec2(0, 1));
    let n = normalize(cross(select(d, u, abs(u.z) < abs(d.z)), select(r, l, abs(l.z) < abs(r.z))));
    let reach = 0.9; let wide = min(reach / (-c.z * frame.lens.y) * frame.size.y * 0.5, 160.0);
    let k = f32((id.x & 3u) + 4u * (id.y & 3u)); let turn = fract(k * 0.61803399); let jump = fract(k * 0.7548777 + 0.3);
    var sum = 0.0;
    for (var s = 0u; s < TURNS; s++) {
        let a = (f32(s) + turn) * PI / f32(TURNS); let dir = vec2(cos(a), sin(a));
        let v = normalize(-c); let sd = normalize(vec3(dir.x, -dir.y, 0.0) - v * dot(vec3(dir.x, -dir.y, 0.0), v)); let ax = normalize(cross(sd, v));
        let np = n - ax * dot(n, ax); let nl = length(np) + 1e-5; let g = sign(dot(np, sd)) * acos(clamp(dot(np, v) / nl, -1.0, 1.0));
        var h = vec2(-1.0);
        for (var side = 0u; side < 2u; side++) {
            for (var t = 0u; t < STEPS; t++) {
                let f = (f32(t) + jump) / f32(STEPS); let o = dir * (1.5 + f * f * wide) * select(-1.0, 1.0, side == 1u);
                let e = place(px + vec2<i32>(round(o))) - c; let len = length(e); let fade = clamp(1.0 - len / reach, 0.0, 1.0);
                let up = mix(-1.0, dot(e / max(len, 1e-4), v), fade);
                if side == 0u { h.x = max(h.x, up); } else { h.y = max(h.y, up); }
            }
        }
        let h0 = g + max(-acos(h.x) - g, -PI / 2.0); let h1 = g + min(acos(h.y) - g, PI / 2.0);
        sum += nl * 0.25 * ((cos(g) + 2.0 * h0 * sin(g) - cos(2.0 * h0 - g)) + (cos(g) + 2.0 * h1 * sin(g) - cos(2.0 * h1 - g)));
    }
    textureStore(out, vec2<i32>(id.xy), vec4(clamp(pow(sum / f32(TURNS), 1.4), 0.0, 1.0)));
}
@compute @workgroup_size(8, 8)
fn smooth_out(@builtin(global_invocation_id) id: vec3<u32>) {
    let size = vec2<i32>(textureDimensions(out)); let p = vec2<i32>(id.xy); if any(p >= size) { return; }
    let z = far(p * 2); var sum = 0.0; var w = 0.0;
    for (var y = -2; y < 2; y++) { for (var x = -2; x < 2; x++) {
        let q = clamp(p + vec2(x, y), vec2(0), size - 1); let k = 1.0 / (0.02 + abs(far(q * 2) - z) / z * 8.0);
        sum += textureLoad(raw, q, 0).r * k; w += k;
    } }
    textureStore(out, p, vec4(sum / w));
}
