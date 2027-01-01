// Puts the shadows of everything that never moves under those of the things that do.
@group(0) @binding(0) var still: texture_depth_2d;

@vertex fn copy_vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> { return vec4(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 0.0, 1.0); }
@fragment fn copy_fs(@builtin(position) p: vec4<f32>) -> @builtin(frag_depth) f32 { return textureLoad(still, vec2<i32>(p.xy), 0); }
@vertex fn wipe_vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> { return vec4(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 1.0, 1.0); }
