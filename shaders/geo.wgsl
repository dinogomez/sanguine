@group(1) @binding(1) var<uniform> frame: Frame;
@group(0) @binding(1) var<storage, read> verts: array<Vert>;
@group(0) @binding(2) var<storage, read> mats: array<Mat>;
@group(0) @binding(3) var<storage, read> bodies: array<vec4<f32>>; // colour laid over each body, w: how much
@group(0) @binding(4) var tex_smp: sampler;
@group(0) @binding(5) var textures: binding_array<texture_2d<f32>>;
@group(1) @binding(0) var<uniform> eye_proj: mat4x4<f32>; // the camera, or one shadow's own view
struct Flat { @invariant @builtin(position) at: vec4<f32> }
struct Holed { @invariant @builtin(position) at: vec4<f32>, @location(0) uv: vec2<f32>, @location(1) @interpolate(flat) mat: u32 }
fn at(i: u32) -> vec4<f32> { return eye_proj * vec4(verts[i].px, verts[i].py, verts[i].pz, 1.0); }
@vertex fn depth_vs(@builtin(vertex_index) i: u32) -> Flat { return Flat(at(i)); }
@vertex fn holed_vs(@builtin(vertex_index) i: u32) -> Holed { return Holed(at(i), vec2(verts[i].u, verts[i].v), (verts[i].b_id >> 16u) & 1023u); }
@fragment fn holed_fs(i: Holed) { if textureSample(textures[mats[i.mat].tex], tex_smp, i.uv).a < mats[i.mat].cut { discard; } }
// chains: each of the pixel's four samples asks the picture itself, so thin links get smooth edges
@fragment fn holed_ms_fs(i: Holed) -> @builtin(sample_mask) u32 {
    let t = mats[i.mat].tex; let dx = dpdx(i.uv); let dy = dpdy(i.uv);
    var at = array<vec2<f32>, 4>(vec2(-0.125, -0.375), vec2(0.375, -0.125), vec2(-0.375, 0.125), vec2(0.125, 0.375));
    var m = 0u;
    for (var s = 0u; s < 4u; s++) { if textureSampleGrad(textures[t], tex_smp, i.uv + dx * at[s].x + dy * at[s].y, dx * 0.5, dy * 0.5).a >= mats[i.mat].cut { m |= 1u << s; } }
    return m;
}
