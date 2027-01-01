// Words and panels, in pixels, over the finished picture.
struct Card { at: vec4<f32>, uv: vec4<f32>, color: vec4<f32>, edge: vec4<f32>, k: vec4<f32> }
@group(0) @binding(0) var<uniform> frame: Frame;
@group(0) @binding(1) var<storage, read> cards: array<Card>;
@group(0) @binding(2) var letters: texture_2d<f32>;
@group(0) @binding(3) var smp: sampler;
struct C { @builtin(position) at: vec4<f32>, @location(0) uv: vec2<f32>, @location(1) q: vec2<f32>, @location(2) @interpolate(flat) i: u32 }
@vertex fn card_vs(@builtin(vertex_index) v: u32, @builtin(instance_index) i: u32) -> C {
    var q = array<vec2<f32>, 6>(vec2(0.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 1.0), vec2(0.0, 0.0), vec2(1.0, 1.0), vec2(1.0, 0.0));
    let c = cards[i]; let p = (c.at.xy + q[v] * c.at.zw) * frame.size.zw * 2.0 - 1.0;
    return C(vec4(p.x, -p.y, 0.0, 1.0), mix(c.uv.xy, c.uv.zw, q[v]), q[v] * c.at.zw, i);
}
@fragment fn card_fs(i: C) -> @location(0) vec4<f32> {
    let c = cards[i.i];
    let d = textureSampleLevel(letters, smp, i.uv, 0.0).r; let wide = fwidth(d);
    if c.k.x > 0.5 {
        let s = max(c.k.y, 0.0); let ink = smoothstep(0.5 - wide * 0.7, 0.5 + wide * 0.7, d); let halo = smoothstep(0.12, 0.5, d) * s;
        let a = max(ink, halo); return vec4(mix(c.edge.rgb, c.color.rgb, ink / max(a, 1e-4)), a * c.color.a);
    }
    let e = min(min(i.q.x, i.q.y), min(c.at.z - i.q.x, c.at.w - i.q.y));
    return select(c.color, c.edge, e < c.k.y);
}
