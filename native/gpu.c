/* The graphics card, as small numbered handles over wgpu-native (Vulkan, or Direct3D 12 on Windows).
   No engine decisions live here: what is drawn, in which order and with which shaders is all in Blood. */
#include <SDL3/SDL.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <webgpu/wgpu.h>

#define MAX 4096
#define SV(s) ((WGPUStringView){(s), WGPU_STRLEN})
typedef enum { NONE, BUFFER, TEXTURE, VIEW, SAMPLER, LAYOUT, GROUP, SHADER, RENDER, COMPUTE } Kind;
static struct { Kind kind; void *p; uint64_t size; uint32_t w, h, fmt; } H[MAX];
static uint32_t Hn = 1, freed[MAX], nfreed;
static WGPUInstance inst; static WGPUAdapter adapter; static WGPUDevice dev; static WGPUQueue queue;
static WGPUSurface surface; static WGPUSurfaceTexture frame_tex; static uint32_t frame_view, surf_fmt, surf_w, surf_h;
static WGPUCommandEncoder enc; static WGPURenderPassEncoder rp; static WGPUComputePassEncoder cp;
static char info[512]; static int errors; static int has_time, prefer, kind, small_light;
SDL_Window *plat_window(void);

static uint32_t put(Kind k, void *p) {
    if (!p) { fprintf(stderr, "gpu: creating a kind %d object failed\n", k); errors++; return 0; }
    uint32_t i = nfreed ? freed[--nfreed] : Hn++;
    if (i >= MAX) { fprintf(stderr, "gpu: out of handles\n"); exit(3); }
    H[i].kind = k; H[i].p = p; H[i].size = 0; return i;
}
static void *get(uint32_t i, Kind k) {
    if (i == 0 || i >= Hn || H[i].kind != k) { fprintf(stderr, "gpu: handle %u is not a kind %d (it is %d)\n", i, k, i < Hn ? (int)H[i].kind : -1); exit(3); }
    return H[i].p;
}
static void on_error(WGPUDevice const *d, WGPUErrorType t, WGPUStringView m, void *a, void *b) {
    if (errors++ < 12) fprintf(stderr, "gpu error %d: %.*s\n", t, (int)(m.length == WGPU_STRLEN ? strlen(m.data) : m.length), m.data);
}
static void on_adapter(WGPURequestAdapterStatus s, WGPUAdapter a, WGPUStringView m, void *u, void *b) { if (s == WGPURequestAdapterStatus_Success) *(WGPUAdapter *)u = a; else fprintf(stderr, "gpu: no adapter: %.*s\n", (int)m.length, m.data); }
static void on_device(WGPURequestDeviceStatus s, WGPUDevice a, WGPUStringView m, void *u, void *b) { if (s == WGPURequestDeviceStatus_Success) *(WGPUDevice *)u = a; else fprintf(stderr, "gpu: no device: %.*s\n", (int)m.length, m.data); }

/* before gpu_init. 0: the fastest card, 1: the one that saves power, 2: none, the processor draws */
void gpu_prefer(int32_t what) { prefer = what; }
/* 1 a card of its own, 2 built into the processor, 3 none: the processor draws, 4 unknown */
int32_t gpu_kind(void) { return kind; }
/* whether the card can draw into the small format for light (11, 11 and 10 bits) */
int32_t gpu_small_light(void) { return small_light; }
/* api: 0 picks the system's own, 1 Vulkan, 2 Direct3D 12 */
int32_t gpu_init(int32_t api) {
#ifdef _WIN32
    int32_t own = 2;
#else
    int32_t own = 1;
#endif
    if (api == 0) api = own;
    // a second try starts clean, or it would take up the card the first one failed on
    if (queue) wgpuQueueRelease(queue);
    if (dev) wgpuDeviceRelease(dev);
    if (adapter) wgpuAdapterRelease(adapter);
    if (surface) wgpuSurfaceRelease(surface);
    if (inst) wgpuInstanceRelease(inst);
    queue = NULL; dev = NULL; adapter = NULL; surface = NULL; inst = NULL; has_time = 0;
    WGPUInstanceExtras x = {.chain = {.sType = (WGPUSType)WGPUSType_InstanceExtras}};
#ifdef _WIN32
    x.backends = api == 2 ? WGPUInstanceBackend_DX12 : WGPUInstanceBackend_Vulkan;
#else
    x.backends = WGPUInstanceBackend_Vulkan;
#endif
    WGPUInstanceDescriptor id = {.nextInChain = &x.chain};
    inst = wgpuCreateInstance(&id);
    if (!inst) return 0;
    SDL_Window *w = plat_window();
    if (w) {
        SDL_PropertiesID p = SDL_GetWindowProperties(w);
#ifdef _WIN32
        WGPUSurfaceSourceWindowsHWND s = {.chain = {.sType = WGPUSType_SurfaceSourceWindowsHWND},
            .hinstance = SDL_GetPointerProperty(p, SDL_PROP_WINDOW_WIN32_INSTANCE_POINTER, NULL), .hwnd = SDL_GetPointerProperty(p, SDL_PROP_WINDOW_WIN32_HWND_POINTER, NULL)};
        WGPUChainedStruct *from = &s.chain;
#else
        WGPUSurfaceSourceXlibWindow x11 = {.chain = {.sType = WGPUSType_SurfaceSourceXlibWindow},
            .display = SDL_GetPointerProperty(p, SDL_PROP_WINDOW_X11_DISPLAY_POINTER, NULL), .window = (uint64_t)SDL_GetNumberProperty(p, SDL_PROP_WINDOW_X11_WINDOW_NUMBER, 0)};
        WGPUSurfaceSourceWaylandSurface way = {.chain = {.sType = WGPUSType_SurfaceSourceWaylandSurface},
            .display = SDL_GetPointerProperty(p, SDL_PROP_WINDOW_WAYLAND_DISPLAY_POINTER, NULL), .surface = SDL_GetPointerProperty(p, SDL_PROP_WINDOW_WAYLAND_SURFACE_POINTER, NULL)};
        WGPUChainedStruct *from = way.surface ? &way.chain : &x11.chain;
#endif
        WGPUSurfaceDescriptor sd = {.nextInChain = from};
        surface = wgpuInstanceCreateSurface(inst, &sd);
    }
    WGPURequestAdapterOptions o = {.powerPreference = prefer == 1 ? WGPUPowerPreference_LowPower : WGPUPowerPreference_HighPerformance, .forceFallbackAdapter = prefer == 2, .compatibleSurface = surface, .featureLevel = WGPUFeatureLevel_Core};
    wgpuInstanceRequestAdapter(inst, &o, (WGPURequestAdapterCallbackInfo){.mode = WGPUCallbackMode_AllowProcessEvents, .callback = on_adapter, .userdata1 = &adapter});
    for (int i = 0; i < 1000 && !adapter; i++) wgpuInstanceProcessEvents(inst);
    if (!adapter) return 0;
    WGPUAdapterInfo ai = {0};
    wgpuAdapterGetInfo(adapter, &ai);
    snprintf(info, sizeof info, "%.*s, %s", (int)ai.device.length, ai.device.data, ai.backendType == WGPUBackendType_D3D12 ? "Direct3D 12" : ai.backendType == WGPUBackendType_Vulkan ? "Vulkan" : "other");
    kind = ai.adapterType; small_light = 0;
    WGPUFeatureName need[8]; size_t n = 0;
    WGPUFeatureName want[] = {(WGPUFeatureName)WGPUNativeFeature_TextureBindingArray, (WGPUFeatureName)WGPUNativeFeature_SampledTextureAndStorageBufferArrayNonUniformIndexing, WGPUFeatureName_TimestampQuery, WGPUFeatureName_Float32Filterable, WGPUFeatureName_RG11B10UfloatRenderable};
    for (size_t i = 0; i < sizeof want / sizeof *want; i++) {
        if (wgpuAdapterHasFeature(adapter, want[i])) { need[n++] = want[i]; if (want[i] == WGPUFeatureName_TimestampQuery) has_time = 1; if (want[i] == WGPUFeatureName_RG11B10UfloatRenderable) small_light = 1; }
        else if (i < 2) { fprintf(stderr, "gpu: %s cannot index many textures in one draw\n", info); return 0; }
    }
    WGPUNativeLimits nl = {.chain = {.sType = (WGPUSType)WGPUSType_NativeLimits}};
    WGPULimits lim = {.nextInChain = (WGPUChainedStruct *)&nl};
    wgpuAdapterGetLimits(adapter, &lim);
    nl.maxImmediateSize = 0;
    WGPUDeviceDescriptor dd = {.requiredFeatureCount = n, .requiredFeatures = need, .requiredLimits = &lim, .uncapturedErrorCallbackInfo = {.callback = on_error}};
    wgpuAdapterRequestDevice(adapter, &dd, (WGPURequestDeviceCallbackInfo){.mode = WGPUCallbackMode_AllowProcessEvents, .callback = on_device, .userdata1 = &dev});
    for (int i = 0; i < 1000 && !dev; i++) wgpuInstanceProcessEvents(inst);
    if (!dev) return 0;
    queue = wgpuDeviceGetQueue(dev);
    return 1;
}
uint32_t gpu_info(uint8_t *out, size_t cap) { size_t n = strlen(info); if (n > cap) n = cap; memcpy(out, info, n); return (uint32_t)n; }
int32_t gpu_errors(void) { return errors; }

/* ---- making things ---- */
uint32_t gpu_buffer(uint64_t size, uint32_t usage) {
    WGPUBufferDescriptor d = {.size = (size + 3) & ~3ull, .usage = usage};
    uint32_t h = put(BUFFER, wgpuDeviceCreateBuffer(dev, &d)); H[h].size = d.size; return h;
}
void gpu_write(uint32_t b, uint64_t at, const uint8_t *data, size_t n) { if (n) wgpuQueueWriteBuffer(queue, get(b, BUFFER), at, data, n & ~(size_t)3); }
/* dim: 2 or 3 */
uint32_t gpu_texture(uint32_t w, uint32_t h, uint32_t layers, uint32_t mips, uint32_t samples, uint32_t fmt, uint32_t usage, uint32_t dim) {
    WGPUTextureDescriptor d = {.usage = usage, .dimension = dim == 3 ? WGPUTextureDimension_3D : WGPUTextureDimension_2D, .size = {w, h, layers}, .format = fmt, .mipLevelCount = mips, .sampleCount = samples};
    uint32_t i = put(TEXTURE, wgpuDeviceCreateTexture(dev, &d)); H[i].w = w; H[i].h = h; H[i].fmt = fmt; return i;
}
void gpu_tex_write(uint32_t t, uint32_t mip, uint32_t layer, uint32_t w, uint32_t h, uint32_t d, uint32_t row, const uint8_t *data, size_t n) {
    WGPUTexelCopyTextureInfo dst = {.texture = get(t, TEXTURE), .mipLevel = mip, .origin = {0, 0, layer}, .aspect = WGPUTextureAspect_All};
    WGPUTexelCopyBufferLayout l = {.bytesPerRow = row, .rowsPerImage = h};
    WGPUExtent3D e = {w, h, d};
    wgpuQueueWriteTexture(queue, &dst, data, n, &l, &e);
}
/* dim: 2 flat, 3 array, 4 cube, 6 volume (the WebGPU numbers) */
uint32_t gpu_view(uint32_t t, uint32_t dim, uint32_t mip, uint32_t mips, uint32_t layer, uint32_t layers) {
    WGPUTextureViewDescriptor d = {.format = H[t].fmt, .dimension = dim, .baseMipLevel = mip, .mipLevelCount = mips, .baseArrayLayer = layer, .arrayLayerCount = layers, .aspect = WGPUTextureAspect_All};
    return put(VIEW, wgpuTextureCreateView(get(t, TEXTURE), &d));
}
/* kind: 0 nearest clamp, 1 linear clamp, 2 linear repeat with anisotropy, 3 shadow comparison */
uint32_t gpu_sampler(uint32_t kind, uint32_t aniso) {
    WGPUAddressMode a = kind == 2 ? WGPUAddressMode_Repeat : WGPUAddressMode_ClampToEdge;
    WGPUFilterMode f = kind ? WGPUFilterMode_Linear : WGPUFilterMode_Nearest;
    WGPUSamplerDescriptor d = {.addressModeU = a, .addressModeV = a, .addressModeW = a, .magFilter = f, .minFilter = f, .mipmapFilter = kind ? WGPUMipmapFilterMode_Linear : WGPUMipmapFilterMode_Nearest,
        .lodMaxClamp = 32, .compare = kind == 3 ? WGPUCompareFunction_LessEqual : WGPUCompareFunction_Undefined, .maxAnisotropy = aniso ? aniso : 1};
    return put(SAMPLER, wgpuDeviceCreateSampler(dev, &d));
}
void gpu_free(uint32_t h) {
    if (!h) return;
    switch (H[h].kind) {
    case BUFFER: wgpuBufferRelease(H[h].p); break;
    case TEXTURE: wgpuTextureRelease(H[h].p); break;
    case VIEW: wgpuTextureViewRelease(H[h].p); break;
    case GROUP: wgpuBindGroupRelease(H[h].p); break;
    case SHADER: wgpuShaderModuleRelease(H[h].p); break;
    case RENDER: wgpuRenderPipelineRelease(H[h].p); break;
    case COMPUTE: wgpuComputePipelineRelease(H[h].p); break;
    case SAMPLER: wgpuSamplerRelease(H[h].p); break;
    case LAYOUT: wgpuBindGroupLayoutRelease(H[h].p); break;
    default: return;
    }
    H[h].kind = NONE; freed[nfreed++] = h;
}
/* rows of four: binding, kind, format or count, unused. The kinds are listed in gpu.blood. */
uint32_t gpu_layout(const uint32_t *e, size_t n) {
    WGPUBindGroupLayoutEntry b[32] = {0}; WGPUBindGroupLayoutEntryExtras many[32] = {0};
    size_t k = n / 4;
    for (size_t i = 0; i < k; i++, e += 4) {
        WGPUBindGroupLayoutEntry *x = &b[i];
        x->binding = e[0]; x->visibility = WGPUShaderStage_Vertex | WGPUShaderStage_Fragment | WGPUShaderStage_Compute;
        switch (e[1]) {
        case 1: x->buffer.type = WGPUBufferBindingType_Uniform; break;
        case 2: x->buffer.type = WGPUBufferBindingType_ReadOnlyStorage; break;
        case 3: x->buffer.type = WGPUBufferBindingType_Storage; x->visibility = WGPUShaderStage_Compute; break;
        case 4: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_Float, .viewDimension = WGPUTextureViewDimension_2D}; break;
        case 5: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_UnfilterableFloat, .viewDimension = WGPUTextureViewDimension_2D}; break;
        case 6: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_Depth, .viewDimension = WGPUTextureViewDimension_2D}; break;
        case 7: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_Depth, .viewDimension = WGPUTextureViewDimension_2D, .multisampled = 1}; break;
        case 8: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_Depth, .viewDimension = WGPUTextureViewDimension_2DArray}; break;
        case 9: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_Float, .viewDimension = WGPUTextureViewDimension_3D}; break;
        case 10: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_UnfilterableFloat, .viewDimension = WGPUTextureViewDimension_2D, .multisampled = 1}; break;
        case 11: x->sampler.type = WGPUSamplerBindingType_Filtering; break;
        case 12: x->sampler.type = WGPUSamplerBindingType_Comparison; break;
        case 13: x->storageTexture = (WGPUStorageTextureBindingLayout){.access = WGPUStorageTextureAccess_WriteOnly, .format = e[2], .viewDimension = WGPUTextureViewDimension_2D}; x->visibility = WGPUShaderStage_Compute; break;
        case 14: x->storageTexture = (WGPUStorageTextureBindingLayout){.access = WGPUStorageTextureAccess_WriteOnly, .format = e[2], .viewDimension = WGPUTextureViewDimension_3D}; x->visibility = WGPUShaderStage_Compute; break;
        case 15: x->texture = (WGPUTextureBindingLayout){.sampleType = WGPUTextureSampleType_Float, .viewDimension = WGPUTextureViewDimension_2D}; x->visibility = WGPUShaderStage_Fragment;
            many[i] = (WGPUBindGroupLayoutEntryExtras){.chain = {.sType = (WGPUSType)WGPUSType_BindGroupLayoutEntryExtras}, .count = e[2]}; x->nextInChain = &many[i].chain; break;
        default: fprintf(stderr, "gpu: no binding kind %u\n", e[1]); exit(3);
        }
    }
    WGPUBindGroupLayoutDescriptor d = {.entryCount = k, .entries = b};
    return put(LAYOUT, wgpuDeviceCreateBindGroupLayout(dev, &d));
}
/* pairs of binding, handle. `many` fills the one binding that holds an array of textures. */
uint32_t gpu_group(uint32_t layout, const uint32_t *e, size_t n, uint32_t many_at, const uint32_t *many, size_t nmany) {
    WGPUBindGroupEntry b[32] = {0}; size_t k = n / 2;
    for (size_t i = 0; i < k; i++, e += 2) {
        uint32_t h = e[1];
        b[i].binding = e[0];
        switch (h < Hn ? H[h].kind : NONE) {
        case BUFFER: b[i].buffer = H[h].p; b[i].size = H[h].size; break;
        case VIEW: b[i].textureView = H[h].p; break;
        case SAMPLER: b[i].sampler = H[h].p; break;
        default: fprintf(stderr, "gpu: binding %u got handle %u, which cannot be bound\n", e[0], h); exit(3);
        }
    }
    WGPUBindGroupEntryExtras x = {.chain = {.sType = (WGPUSType)WGPUSType_BindGroupEntryExtras}};
    WGPUTextureView *views = NULL;
    if (nmany) {
        views = malloc(nmany * sizeof *views);
        for (size_t i = 0; i < nmany; i++) views[i] = get(many[i], VIEW);
        x.textureViews = views; x.textureViewCount = nmany;
        b[k].binding = many_at; b[k].nextInChain = &x.chain; k++;
    }
    WGPUBindGroupDescriptor d = {.layout = get(layout, LAYOUT), .entryCount = k, .entries = b};
    uint32_t g = put(GROUP, wgpuDeviceCreateBindGroup(dev, &d));
    free(views); return g;
}
uint32_t gpu_shader(const uint8_t *src, size_t n) {
    WGPUShaderSourceWGSL w = {.chain = {.sType = WGPUSType_ShaderSourceWGSL}, .code = {(const char *)src, n}};
    WGPUShaderModuleDescriptor d = {.nextInChain = &w.chain};
    return put(SHADER, wgpuDeviceCreateShaderModule(dev, &d));
}
static WGPUPipelineLayout layouts(const uint32_t *l, size_t n) {
    WGPUBindGroupLayout b[4]; for (size_t i = 0; i < n; i++) b[i] = get(l[i], LAYOUT);
    WGPUPipelineLayoutDescriptor d = {.bindGroupLayoutCount = n, .bindGroupLayouts = b};
    return wgpuDeviceCreatePipelineLayout(dev, &d);
}
uint32_t gpu_compute_pipe(uint32_t shader, const char *entry, const uint32_t *l, size_t n) {
    WGPUComputePipelineDescriptor d = {.label = SV(entry), .layout = layouts(l, n), .compute = {.module = get(shader, SHADER), .entryPoint = SV(entry)}};
    return put(COMPUTE, wgpuDeviceCreateComputePipeline(dev, &d));
}
/* o: colour format (0 none), blend (0 none, 1 alpha, 2 add, 3 premultiplied, 4 light that never goes past white), depth format (0 none), depth test (WebGPU number), depth write, samples, cull (0 none, 1 back, 2 front), bias, second colour format */
uint32_t gpu_render_pipe(uint32_t shader, const char *vs, const char *fs, const uint32_t *l, size_t n, const int32_t *o, size_t no, float slope) {
    WGPUBlendState bl = {.color = {WGPUBlendOperation_Add, WGPUBlendFactor_SrcAlpha, WGPUBlendFactor_OneMinusSrcAlpha}, .alpha = {WGPUBlendOperation_Add, WGPUBlendFactor_One, WGPUBlendFactor_OneMinusSrcAlpha}};
    if (o[1] == 2) { bl.color.srcFactor = WGPUBlendFactor_One; bl.color.dstFactor = WGPUBlendFactor_One; bl.alpha.dstFactor = WGPUBlendFactor_One; }
    if (o[1] == 4) bl.color = bl.alpha = (WGPUBlendComponent){WGPUBlendOperation_Add, WGPUBlendFactor_One, WGPUBlendFactor_OneMinusSrc};
    if (o[1] == 3) bl.color.srcFactor = WGPUBlendFactor_One;
    WGPUColorTargetState ct[2] = {{.format = o[0], .blend = o[1] ? &bl : NULL, .writeMask = WGPUColorWriteMask_All}, {.format = o[8], .writeMask = WGPUColorWriteMask_All}};
    WGPUFragmentState fr = {.module = get(shader, SHADER), .entryPoint = SV(fs), .targetCount = o[0] ? (o[8] ? 2 : 1) : 0, .targets = ct};
    WGPUStencilFaceState keep = {WGPUCompareFunction_Always, WGPUStencilOperation_Keep, WGPUStencilOperation_Keep, WGPUStencilOperation_Keep};
    WGPUDepthStencilState ds = {.format = o[2], .depthWriteEnabled = o[4] ? WGPUOptionalBool_True : WGPUOptionalBool_False, .depthCompare = o[3], .stencilFront = keep, .stencilBack = keep, .depthBias = o[7], .depthBiasSlopeScale = slope};
    WGPURenderPipelineDescriptor d = {.label = SV(vs), .layout = layouts(l, n), .vertex = {.module = get(shader, SHADER), .entryPoint = SV(vs)},
        .primitive = {.topology = WGPUPrimitiveTopology_TriangleList, .frontFace = WGPUFrontFace_CCW, .cullMode = o[6] == 1 ? WGPUCullMode_Back : o[6] == 2 ? WGPUCullMode_Front : WGPUCullMode_None},
        .depthStencil = o[2] ? &ds : NULL, .multisample = {.count = o[5], .mask = ~0u}, .fragment = fs[0] ? &fr : NULL};
    return put(RENDER, wgpuDeviceCreateRenderPipeline(dev, &d));
}

/* ---- timing: two stamps a pass, read back a few frames later ---- */
#define PASSES 64
#define RING 4
static WGPUQuerySet qs; static WGPUBuffer qbuf, qread[RING]; static int qstate[RING], qused[RING], qslot = -1, qn; static double qns[PASSES]; static int qcount; static uint32_t drawing, qframe[RING], timed;
static void on_times(WGPUMapAsyncStatus s, WGPUStringView m, void *u, void *b) {
    int r = (int)(intptr_t)u;
    if (s == WGPUMapAsyncStatus_Success) {
        const uint64_t *t = wgpuBufferGetConstMappedRange(qread[r], 0, PASSES * 16);
        for (int i = 0; i < qused[r]; i++) qns[i] = t[i * 2 + 1] >= t[i * 2] ? (double)(t[i * 2 + 1] - t[i * 2]) : 0;
        qcount = qused[r]; timed = qframe[r]; wgpuBufferUnmap(qread[r]);
    }
    qstate[r] = 0;
}
static WGPUPassTimestampWrites *stamp(WGPUPassTimestampWrites *w) {
    if (qslot < 0 || qn >= PASSES) return NULL;
    *w = (WGPUPassTimestampWrites){.querySet = qs, .beginningOfPassWriteIndex = qn * 2, .endOfPassWriteIndex = qn * 2 + 1}; return w;
}
/* milliseconds the card spent on pass i of a recent frame */
float gpu_pass_ms(uint32_t i) { return i < (uint32_t)qcount ? (float)(qns[i] / 1e6) : 0; }
uint32_t gpu_pass_count(void) { return qcount; }
/* which frame those times are from, counted from 1 by gpu_begin */
uint32_t gpu_pass_frame(void) { return timed; }

/* ---- the window's picture ---- */
/* vsync 0 shows frames as fast as they come. Returns the format, 0 without a window. */
uint32_t gpu_resize(uint32_t w, uint32_t h, int32_t vsync) {
    if (!surface || !w || !h) return 0;
    WGPUSurfaceCapabilities c = {0}; wgpuSurfaceGetCapabilities(surface, adapter, &c);
    surf_fmt = c.formats[0];
    for (size_t i = 0; i < c.formatCount; i++) if (c.formats[i] == WGPUTextureFormat_BGRA8Unorm || c.formats[i] == WGPUTextureFormat_RGBA8Unorm) { surf_fmt = c.formats[i]; break; }
    WGPUPresentMode pm = WGPUPresentMode_Fifo;
    if (!vsync) for (size_t i = 0; i < c.presentModeCount; i++) if (c.presentModes[i] == WGPUPresentMode_Immediate) pm = WGPUPresentMode_Immediate; else if (c.presentModes[i] == WGPUPresentMode_Mailbox && pm == WGPUPresentMode_Fifo) pm = WGPUPresentMode_Mailbox;
    WGPUSurfaceConfiguration s = {.device = dev, .format = surf_fmt, .usage = WGPUTextureUsage_RenderAttachment, .width = w, .height = h, .alphaMode = WGPUCompositeAlphaMode_Auto, .presentMode = pm};
    wgpuSurfaceConfigure(surface, &s); surf_w = w; surf_h = h;
    wgpuSurfaceCapabilitiesFreeMembers(c); return surf_fmt;
}
/* The view to draw the finished picture into, 0 when the window has none right now (minimised, or just resized). */
uint32_t gpu_acquire(void) {
    if (!surface) return 0;
    wgpuSurfaceGetCurrentTexture(surface, &frame_tex);
    if (frame_tex.status > WGPUSurfaceGetCurrentTextureStatus_SuccessSuboptimal) { if (frame_tex.texture) wgpuTextureRelease(frame_tex.texture); frame_tex.texture = NULL; return 0; }
    return frame_view = put(VIEW, wgpuTextureCreateView(frame_tex.texture, NULL));
}
void gpu_begin(void) {
    WGPUCommandEncoderDescriptor d = {0}; enc = wgpuDeviceCreateCommandEncoder(dev, &d);
    if (has_time && !qs) {
        WGPUQuerySetDescriptor q = {.type = WGPUQueryType_Timestamp, .count = PASSES * 2}; qs = wgpuDeviceCreateQuerySet(dev, &q);
        WGPUBufferDescriptor b = {.size = PASSES * 16, .usage = WGPUBufferUsage_QueryResolve | WGPUBufferUsage_CopySrc}; qbuf = wgpuDeviceCreateBuffer(dev, &b);
        b.usage = WGPUBufferUsage_MapRead | WGPUBufferUsage_CopyDst; for (int i = 0; i < RING; i++) qread[i] = wgpuDeviceCreateBuffer(dev, &b);
    }
    qn = 0; qslot = -1; drawing++;
    if (qs) for (int i = 0; i < RING; i++) if (!qstate[i]) { qslot = i; break; }
}
void gpu_end(void) {
    if (qslot >= 0 && qn) { wgpuCommandEncoderResolveQuerySet(enc, qs, 0, qn * 2, qbuf, 0); wgpuCommandEncoderCopyBufferToBuffer(enc, qbuf, 0, qread[qslot], 0, PASSES * 16); }
    WGPUCommandBuffer c = wgpuCommandEncoderFinish(enc, NULL); wgpuQueueSubmit(queue, 1, &c); wgpuCommandBufferRelease(c); wgpuCommandEncoderRelease(enc);
    if (qslot >= 0 && qn) { qstate[qslot] = 1; qused[qslot] = qn; qframe[qslot] = drawing; wgpuBufferMapAsync(qread[qslot], WGPUMapMode_Read, 0, PASSES * 16, (WGPUBufferMapCallbackInfo){.mode = WGPUCallbackMode_AllowProcessEvents, .callback = on_times, .userdata1 = (void *)(intptr_t)qslot}); }
    if (frame_view) { wgpuSurfacePresent(surface); gpu_free(frame_view); wgpuTextureRelease(frame_tex.texture); frame_view = 0; }
    wgpuDevicePoll(dev, 0, NULL); wgpuInstanceProcessEvents(inst);
}
void gpu_wait(void) { wgpuDevicePoll(dev, 1, NULL); wgpuInstanceProcessEvents(inst); }

/* ---- recording ---- */
/* c0, c1: colour views (0 none). clear: 1 wipes the colour first. depth_mode: 0 keep, 1 wipe to `far`, 2 read only */
void gpu_pass(uint32_t c0, uint32_t c1, int32_t clear, float r, float g, float b, float a, uint32_t depth, int32_t depth_mode, float far) {
    WGPURenderPassColorAttachment c[2] = {{.view = c0 ? get(c0, VIEW) : NULL, .depthSlice = WGPU_DEPTH_SLICE_UNDEFINED, .loadOp = clear ? WGPULoadOp_Clear : WGPULoadOp_Load, .storeOp = WGPUStoreOp_Store, .clearValue = {r, g, b, a}}};
    if (c1) { c[1] = c[0]; c[1].view = get(c1, VIEW); c[1].clearValue = (WGPUColor){0}; }
    WGPURenderPassDepthStencilAttachment d = {.view = depth ? get(depth, VIEW) : NULL, .depthClearValue = far, .depthReadOnly = depth_mode == 2, .depthLoadOp = depth_mode == 1 ? WGPULoadOp_Clear : depth_mode == 0 ? WGPULoadOp_Load : WGPULoadOp_Undefined, .depthStoreOp = depth_mode == 2 ? WGPUStoreOp_Undefined : WGPUStoreOp_Store};
    WGPUPassTimestampWrites w;
    WGPURenderPassDescriptor p = {.colorAttachmentCount = c0 ? (c1 ? 2 : 1) : 0, .colorAttachments = c, .depthStencilAttachment = depth ? &d : NULL, .timestampWrites = stamp(&w)};
    rp = wgpuCommandEncoderBeginRenderPass(enc, &p);
}
void gpu_compute(void) { WGPUPassTimestampWrites w; WGPUComputePassDescriptor d = {.timestampWrites = stamp(&w)}; cp = wgpuCommandEncoderBeginComputePass(enc, &d); }
void gpu_finish(void) { if (rp) { wgpuRenderPassEncoderEnd(rp); wgpuRenderPassEncoderRelease(rp); rp = NULL; } if (cp) { wgpuComputePassEncoderEnd(cp); wgpuComputePassEncoderRelease(cp); cp = NULL; } qn++; }
void gpu_pipe(uint32_t h) { if (rp) wgpuRenderPassEncoderSetPipeline(rp, get(h, RENDER)); else wgpuComputePassEncoderSetPipeline(cp, get(h, COMPUTE)); }
void gpu_bind(uint32_t at, uint32_t g) { if (rp) wgpuRenderPassEncoderSetBindGroup(rp, at, get(g, GROUP), 0, NULL); else wgpuComputePassEncoderSetBindGroup(cp, at, get(g, GROUP), 0, NULL); }
void gpu_index(uint32_t b) { wgpuRenderPassEncoderSetIndexBuffer(rp, get(b, BUFFER), WGPUIndexFormat_Uint32, 0, H[b].size); }
void gpu_view_rect(float x, float y, float w, float h) { wgpuRenderPassEncoderSetViewport(rp, x, y, w, h, 0, 1); }
void gpu_draw(uint32_t vertices, uint32_t instances, uint32_t first) { wgpuRenderPassEncoderDraw(rp, vertices, instances, 0, first); }
/* rows of four: index count, first index, instance count, first instance */
void gpu_draws(const uint32_t *d, size_t n) { for (size_t i = 0; i + 3 < n; i += 4) wgpuRenderPassEncoderDrawIndexed(rp, d[i], d[i + 2], d[i + 1], 0, d[i + 3]); }
void gpu_dispatch(uint32_t x, uint32_t y, uint32_t z) { wgpuComputePassEncoderDispatchWorkgroups(cp, x, y, z); }

/* ---- reading a finished 8 bit picture back, for captures and tests ---- */
static void on_map(WGPUMapAsyncStatus s, WGPUStringView m, void *u, void *b) { *(int *)u = s == WGPUMapAsyncStatus_Success ? 1 : -1; }
int32_t gpu_read(uint32_t t, uint8_t *out, size_t cap) {
    uint32_t w = H[t].w, h = H[t].h, row = (w * 4 + 255) & ~255u; if (cap < (size_t)w * h * 4) return 0;
    WGPUBufferDescriptor bd = {.size = (uint64_t)row * h, .usage = WGPUBufferUsage_MapRead | WGPUBufferUsage_CopyDst}; WGPUBuffer b = wgpuDeviceCreateBuffer(dev, &bd);
    WGPUCommandEncoderDescriptor ed = {0}; WGPUCommandEncoder e = wgpuDeviceCreateCommandEncoder(dev, &ed);
    WGPUTexelCopyTextureInfo src = {.texture = get(t, TEXTURE), .aspect = WGPUTextureAspect_All}; WGPUTexelCopyBufferInfo dst = {.layout = {.bytesPerRow = row, .rowsPerImage = h}, .buffer = b}; WGPUExtent3D s = {w, h, 1};
    wgpuCommandEncoderCopyTextureToBuffer(e, &src, &dst, &s);
    WGPUCommandBuffer c = wgpuCommandEncoderFinish(e, NULL); wgpuQueueSubmit(queue, 1, &c); wgpuCommandBufferRelease(c); wgpuCommandEncoderRelease(e);
    int ok = 0; wgpuBufferMapAsync(b, WGPUMapMode_Read, 0, bd.size, (WGPUBufferMapCallbackInfo){.mode = WGPUCallbackMode_AllowProcessEvents, .callback = on_map, .userdata1 = &ok});
    for (int i = 0; i < 100 && !ok; i++) gpu_wait();
    if (ok == 1) { const uint8_t *p = wgpuBufferGetConstMappedRange(b, 0, bd.size); for (uint32_t y = 0; y < h; y++) memcpy(out + (size_t)y * w * 4, p + (size_t)y * row, w * 4); wgpuBufferUnmap(b); }
    wgpuBufferRelease(b); return ok == 1;
}
void gpu_write_words(uint32_t b, uint64_t at, const uint32_t *data, size_t n) { gpu_write(b, at, (const uint8_t *)data, n * 4); }
