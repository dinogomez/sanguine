// Words, shapes and pictures, in pixels, over the finished picture. k.x says what a card is.
struct Card { at: vec4<f32>, uv: vec4<f32>, color: vec4<f32>, edge: vec4<f32>, k: vec4<f32> }
@group(0) @binding(0) var<uniform> frame: Frame;
@group(0) @binding(1) var<storage, read> cards: array<Card>;
@group(0) @binding(2) var letters: texture_2d<f32>;
@group(0) @binding(3) var smp: sampler;
@group(0) @binding(4) var album: texture_2d<f32>;
struct C { @builtin(position) at: vec4<f32>, @location(0) uv: vec2<f32>, @location(1) q: vec2<f32>, @location(2) @interpolate(flat) i: u32 }
@vertex fn card_vs(@builtin(vertex_index) v: u32, @builtin(instance_index) i: u32) -> C {
    var q = array<vec2<f32>, 6>(vec2(0.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 1.0), vec2(0.0, 0.0), vec2(1.0, 1.0), vec2(1.0, 0.0));
    let c = cards[i]; let p = (c.at.xy + q[v] * c.at.zw) * frame.size.zw * 2.0 - 1.0;
    return C(vec4(p.x, -p.y, 0.0, 1.0), mix(c.uv.xy, c.uv.zw, q[v]), q[v] * c.at.zw, i);
}
fn over(under: vec4<f32>, c: vec3<f32>, a: f32) -> vec4<f32> { // both straight, not multiplied
    let all = a + under.a * (1.0 - a);
    return vec4((c * a + under.rgb * under.a * (1.0 - a)) / max(all, 1e-5), all);
}
fn cover(d: f32) -> f32 { return clamp(0.5 - d, 0.0, 1.0); }
@fragment fn card_fs(i: C) -> @location(0) vec4<f32> {
    let c = cards[i.i]; let kind = u32(c.k.x + 0.5);
    let d = textureSampleLevel(letters, smp, i.uv, 0.0).r; let painted = textureSampleLevel(album, smp, i.uv, 0.0);
    switch kind {
        case 1u: { return vec4(c.color.rgb, c.color.a * cover((0.5 - d) * c.k.w - c.k.y)); }
        case 5u: { let far = (0.5 - d) * c.k.w / c.k.z; return vec4(c.color.rgb, c.color.a * pow(clamp(1.0 - far, 0.0, 1.0), 1.6)); }
        case 2u: { return painted * c.color * vec4(1.0, 1.0, 1.0, mix(c.k.z, c.k.w, i.q.x / c.at.z)); }
        case 3u: {
            let half = c.at.zw * 0.5 - c.uv.x; let p = abs(i.q - c.at.zw * 0.5);
            let d = max(max(p.x - half.x, p.y - half.y), (p.x + p.y - (half.x + half.y - c.uv.y)) * 0.70710678);
            var out = vec4(0.0);
            if c.k.z > 0.0 {
                let s = abs(i.q - c.at.zw * 0.5 - vec2(0.0, 4.0)) - half; let far = length(max(s, vec2(0.0))) + min(max(s.x, s.y), 0.0);
                out = vec4(0.0, 0.0, 0.0, c.k.z * (1.0 - smoothstep(-13.0, 15.0, far)));
            }
            out = over(out, c.color.rgb, c.color.a * cover(d + c.uv.z));
            if c.k.y > 0.0 {
                out = over(out, vec3(0.0), c.uv.w * cover(abs(d) - c.k.y * 0.5 - 0.9));
                out = over(out, c.edge.rgb, c.edge.a * min(c.k.y, 1.0) * cover(abs(d) - max(c.k.y, 1.0) * 0.5));
            }
            return out;
        }
        case 4u: {
            let t = i.q / c.at.zw; let solid = mix(mix(c.uv.x, c.uv.y, t.x), mix(c.uv.z, c.uv.w, t.x), t.y);
            let ink = mix(c.color, c.edge, t.y); return vec4(ink.rgb, ink.a * solid);
        }
        case 6u: {
            let f = (i.q.y - c.k.y) / c.k.z; let middle = unpack4x8unorm(bitcast<u32>(c.k.w)).rgb;
            var ink = mix(mix(c.color.rgb, middle, clamp((f - 0.14) / 0.34, 0.0, 1.0)), c.edge.rgb, clamp((f - 0.48) / 0.4, 0.0, 1.0));
            var gloss = 0.22;
            if f > 0.16 { gloss = mix(0.22, 0.85, (f - 0.16) / 0.08); } if f > 0.24 { gloss = mix(0.85, 0.7, (f - 0.24) / 0.12); }
            if f > 0.36 { gloss = mix(0.7, 0.12, (f - 0.36) / 0.03); } if f > 0.39 { gloss = mix(0.12, 0.0, clamp((f - 0.39) / 0.13, 0.0, 1.0)); }
            return vec4(mix(ink, vec3(1.0), gloss), c.color.a * cover((0.5 - d) * c.edge.a));
        }
        case 7u: {
            let a = i.q - c.uv.xy; let b = c.uv.zw - c.uv.xy; let t = clamp(dot(a, b) / max(dot(b, b), 1e-4), 0.0, 1.0);
            return vec4(c.color.rgb, c.color.a * cover(length(a - b * t) - c.k.y * 0.5));
        }
        default: {
            let e = min(min(i.q.x, i.q.y), min(c.at.z - i.q.x, c.at.w - i.q.y));
            return select(c.color, c.edge, e < c.k.y);
        }
    }
}
