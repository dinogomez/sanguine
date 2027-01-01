// Bends every moving body once a frame. Shadows, depth and colour then all read the same finished points.
struct Rest { v: Vert, j: vec2<u32>, w: vec2<u32> }
@group(0) @binding(0) var<storage, read> rest: array<Rest>;
@group(0) @binding(1) var<storage, read> joints: array<mat4x4<f32>>;
@group(0) @binding(2) var<storage, read_write> verts: array<Vert>;
@group(0) @binding(3) var<uniform> job: vec4<u32>; // how many points, where they go
@compute @workgroup_size(64)
fn skin(@builtin(global_invocation_id) id: vec3<u32>) {
    if id.x >= job.x { return; }
    let r = rest[id.x];
    let a = unpack2x16unorm(r.w.x); let b = unpack2x16unorm(r.w.y);
    var m = joints[r.j.x & 0xffffu] * a.x;
    if a.y > 0.0 { m += joints[r.j.x >> 16u] * a.y; }
    if b.x > 0.0 { m += joints[r.j.y & 0xffffu] * b.x; }
    if b.y > 0.0 { m += joints[r.j.y >> 16u] * b.y; }
    let p = m * vec4(r.v.px, r.v.py, r.v.pz, 1.0);
    var o = r.v;
    o.px = p.x / p.w; o.py = p.y / p.w; o.pz = p.z / p.w;
    o.n = pack_oct(normalize((m * vec4(oct(r.v.n), 0.0)).xyz));
    verts[job.y + id.x] = o;
}
