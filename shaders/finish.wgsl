// From light to picture: join the samples, let bright things glow, then the approved grade and grain.
@group(0) @binding(0) var<uniform> frame: Frame;
@group(0) @binding(1) var smp: sampler;
@group(0) @binding(2) var film: texture_3d<f32>;
@group(1) @binding(0) var many: texture_multisampled_2d<f32>;
@group(2) @binding(0) var src: texture_2d<f32>;
@group(2) @binding(1) var glow: texture_2d<f32>;
struct F { @builtin(position) at: vec4<f32>, @location(0) uv: vec2<f32> }
@vertex fn full_vs(@builtin(vertex_index) i: u32) -> F { let p = vec2(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0); return F(vec4(p, 0.0, 1.0), vec2(p.x * 0.5 + 0.5, 0.5 - p.y * 0.5)); }
// A plain average leaves jagged edges next to fire. Weighing each sample by how bright it will look does not.
@fragment fn join_fs(i: F) -> @location(0) vec4<f32> {
    var c = vec3(0.0); var w = 0.0;
    for (var s = 0; s < 4; s++) { let v = min(textureLoad(many, vec2<i32>(i.at.xy), s).rgb, vec3(200.0)); let k = 1.0 / (1.0 + luma(v)); c += v * k; w += k; }
    return vec4(c / w, 1.0);
}
@fragment fn down_fs(i: F) -> @location(0) vec4<f32> {
    let t = 1.0 / vec2<f32>(textureDimensions(src)); var c = textureSampleLevel(src, smp, i.uv, 0.0).rgb * 0.125;
    for (var y = -1; y <= 1; y++) { for (var x = -1; x <= 1; x++) { let o = vec2(f32(x), f32(y)); if x != 0 || y != 0 { c += textureSampleLevel(src, smp, i.uv + o * t * 2.0, 0.0).rgb * select(0.0625, 0.03125, x != 0 && y != 0); } } }
    for (var k = 0u; k < 4u; k++) { c += textureSampleLevel(src, smp, i.uv + (vec2(f32(k & 1u), f32(k >> 1u)) * 2.0 - 1.0) * t, 0.0).rgb * 0.125; }
    return vec4(c, 1.0);
}
@fragment fn up_fs(i: F) -> @location(0) vec4<f32> {
    let t = 1.0 / vec2<f32>(textureDimensions(src)); var c = vec3(0.0);
    for (var y = -1; y <= 1; y++) { for (var x = -1; x <= 1; x++) { c += textureSampleLevel(src, smp, i.uv + vec2(f32(x), f32(y)) * t, 0.0).rgb * f32((2 - abs(x)) * (2 - abs(y))) / 16.0; } }
    return vec4(c, 1.0);
}
fn hash(p: vec3<f32>) -> f32 { var q = fract(p * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yxz + 33.33); return fract((q.x + q.y) * q.z); }
@fragment fn finish_fs(i: F) -> @location(0) vec4<f32> {
    var c = mix(textureSampleLevel(src, smp, i.uv, 0.0).rgb, textureSampleLevel(glow, smp, i.uv, 0.0).rgb / 6.0, frame.shade.w);
    c = textureSampleLevel(film, smp, c / (c + 1.0) * (47.0 / 48.0) + 0.5 / 48.0, 0.0).rgb; // Tony McMapface
    c = pow(clamp(c, vec3(0.0), vec3(1.0)), vec3(1.0 / 2.2));
    let grey = dot(c, vec3(0.3, 0.59, 0.11));
    c = mix(vec3(grey), c, frame.grade.x);
    c = mix(c, c * c * (3.0 - 2.0 * c), frame.grade.y);
    c += frame.shade.rgb * (1.0 - smoothstep(0.0, 0.45, grey));
    c *= 1.0 - frame.grade.z * smoothstep(0.32, 0.85, length((i.uv - 0.5) * vec2(1.15, 1.0)));
    let cell = floor(i.uv * frame.size.xy * 720.0 / frame.size.y); let beat = floor(frame.eye.w * 24.0);
    c += (hash(vec3(cell, beat)) + hash(vec3(cell.yx + 17.0, beat + 5.0)) - 1.0) * frame.grade.w * (0.35 + 0.65 * smoothstep(0.02, 0.3, grey));
    c = pow(clamp(c, vec3(0.0), vec3(1.0)), vec3(2.2));
    c = select(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, c <= vec3(0.0031308));
    return vec4(c + (hash(vec3(i.at.xy, beat + 9.0)) - 0.5) / 255.0, 1.0); // no bands in the dark
}
