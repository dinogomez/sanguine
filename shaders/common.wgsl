// What every shader shares: the frame's numbers and how the big buffers are laid out.
// Names in capitals that are not here (TAPS, TURNS, SLICES...) are the level of quality, from quality.blood.
struct Frame {
    view_proj: mat4x4<f32>,
    inv_view_proj: mat4x4<f32>,
    view: mat4x4<f32>,
    eye: vec4<f32>,        // w: seconds
    size: vec4<f32>,       // pixels drawn, 1 / pixels
    fog: vec4<f32>,        // distance haze colour, w: where it starts
    air: vec4<f32>,        // where the haze is full, dust density, first and last metre of the dust volume
    ambient: vec4<f32>,    // light from everywhere, w: exposure
    box_min: vec4<f32>,    // the dusty part of the room, w: how many lights
    box_max: vec4<f32>,    // w: 1 while the water's mirror is drawn
    grade: vec4<f32>,      // colour strength, contrast, darker edges, grain
    shade: vec4<f32>,      // tint of the shadows, w: bloom
    lens: vec4<f32>,       // tan of half the view (x, y), near, lowest height the mirror shows
    window: vec4<f32>,     // pixels of the window, 1 / pixels: more than are drawn when the picture is enlarged
}
struct Vert { px: f32, py: f32, pz: f32, n: u32, u: f32, v: f32, rg: u32, b_id: u32 }
struct Mat { base: vec4<f32>, glow: vec4<f32>, tex: u32, cut: f32, pad0: f32, pad1: f32 }
struct Light { at: vec4<f32>, color: vec4<f32>, dir: vec4<f32>, cone: vec4<f32> }   // see lights.blood
struct Shadow { m: mat4x4<f32>, rect: vec4<f32>, k: vec4<f32> }
const PI = 3.14159265;
const TILES = vec3<u32>(16u, 9u, 24u);

fn oct(p: u32) -> vec3<f32> {
    let e = unpack2x16snorm(p);
    var n = vec3(e, 1.0 - abs(e.x) - abs(e.y));
    let t = max(-n.z, 0.0);
    n.x += select(t, -t, n.x >= 0.0); n.y += select(t, -t, n.y >= 0.0);
    return normalize(n);
}
fn pack_oct(n: vec3<f32>) -> u32 {
    let m = n / (abs(n.x) + abs(n.y) + abs(n.z));
    var e = m.xy;
    if m.z < 0.0 { e = (1.0 - abs(m.yx)) * select(vec2(-1.0), vec2(1.0), m.xy >= vec2(0.0)); }
    return pack2x16snorm(e);
}
fn luma(c: vec3<f32>) -> f32 { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }
