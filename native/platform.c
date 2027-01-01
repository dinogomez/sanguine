/* Window, keys, gamepad, clock, sound output, sound files and font shapes: SDL3 and two single file libraries. */
#include <SDL3/SDL.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#define STB_VORBIS_HEADER_ONLY
#include "stb_vorbis.c"
#define STB_TRUETYPE_IMPLEMENTATION
#define STBTT_STATIC
#include "stb_truetype.h"

static SDL_Window *win; static SDL_Gamepad *pad; static SDL_AudioStream *snd; static uint8_t pressed[SDL_SCANCODE_COUNT], padhit[32], clicked[8]; static int quit, resized; static float wheel;
SDL_Window *plat_window(void) { return win; }
/* 1 fills the screen, 0 goes back to a window, and -1 only asks. Says which it is. */
int32_t plat_full(int32_t on) { if (win && on >= 0) { SDL_SetWindowFullscreen(win, on); SDL_SyncWindow(win); } return win && (SDL_GetWindowFlags(win) & SDL_WINDOW_FULLSCREEN) ? 1 : 0; }
int32_t plat_open(const char *title, int32_t w, int32_t h) {
    if (!SDL_Init(SDL_INIT_VIDEO | SDL_INIT_GAMEPAD)) { fprintf(stderr, "window: %s\n", SDL_GetError()); return 0; }
    win = SDL_CreateWindow(title, w, h, SDL_WINDOW_RESIZABLE | SDL_WINDOW_HIGH_PIXEL_DENSITY);
    if (!win) { fprintf(stderr, "window: %s\n", SDL_GetError()); return 0; }
    return 1;
}
/* 0 goes on, 1 the window was closed, 2 its size changed */
int32_t plat_poll(void) {
    SDL_Event e; memset(pressed, 0, sizeof pressed); memset(padhit, 0, sizeof padhit); memset(clicked, 0, sizeof clicked); resized = 0; wheel = 0;
    while (SDL_PollEvent(&e)) switch (e.type) {
        case SDL_EVENT_QUIT: quit = 1; break;
        case SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED: resized = 1; break;
        case SDL_EVENT_KEY_DOWN: if (!e.key.repeat) pressed[e.key.scancode] = 1;
            if (e.key.scancode == SDL_SCANCODE_F11 && !e.key.repeat) plat_full(!plat_full(-1)); break;
        case SDL_EVENT_MOUSE_BUTTON_DOWN: if (e.button.button < 8) clicked[e.button.button] = 1; break;
        case SDL_EVENT_MOUSE_WHEEL: wheel += e.wheel.y; break;
        case SDL_EVENT_GAMEPAD_ADDED: if (!pad) pad = SDL_OpenGamepad(e.gdevice.which); break;
        case SDL_EVENT_GAMEPAD_REMOVED: if (pad && SDL_GetGamepadID(pad) == e.gdevice.which) { SDL_CloseGamepad(pad); pad = NULL; } break;
        case SDL_EVENT_GAMEPAD_BUTTON_DOWN: if (e.gbutton.button < 32) padhit[e.gbutton.button] = 1; break;
    }
    return quit ? 1 : resized ? 2 : 0;
}
void plat_size(uint32_t *w, uint32_t *h) { int a = 0, b = 0; if (win) SDL_GetWindowSizeInPixels(win, &a, &b); *w = a; *h = b; }
int32_t plat_hit(int32_t k) { return pressed[k]; }
int32_t plat_held(int32_t k) { return SDL_GetKeyboardState(NULL)[k]; }
/* Where the pointer is, in the window's pixels. 0 while it is outside the window. */
int32_t plat_mouse(float *x, float *y) {
    float a, b; SDL_GetMouseState(&a, &b); float k = win ? SDL_GetWindowPixelDensity(win) : 1; *x = a * k; *y = b * k;
    return win && SDL_GetMouseFocus() == win;
}
int32_t plat_clicked(int32_t b) { return clicked[b & 7]; }
/* How far the wheel was turned since the last poll, in notches. Away from the hand is more than 0. */
float plat_wheel(void) { return wheel; }
int32_t plat_pressing(int32_t b) { return (SDL_GetMouseState(NULL, NULL) & SDL_BUTTON_MASK(b)) != 0; }
/* The pointer as a hand, over what can be pressed, or as an arrow. */
void plat_hand(int32_t on) {
    static SDL_Cursor *c[2]; static int now; on = !!on; if (on == now) return;
    if (!c[on]) c[on] = SDL_CreateSystemCursor(on ? SDL_SYSTEM_CURSOR_POINTER : SDL_SYSTEM_CURSOR_DEFAULT); if (c[on]) SDL_SetCursor(c[on]); now = on;
}
int32_t plat_pad_hit(int32_t b) { return padhit[b]; }
float plat_pad_axis(int32_t a) { float v = pad ? SDL_GetGamepadAxis(pad, a) / 32767.f : 0; return v > -0.15f && v < 0.15f ? 0 : v; }
uint64_t plat_ns(void) { return SDL_GetTicksNS(); }
void plat_title(const char *t) { if (win) SDL_SetWindowTitle(win, t); }
void plat_close(void) { if (snd) SDL_DestroyAudioStream(snd); if (win) SDL_DestroyWindow(win); SDL_Quit(); }

/* Stereo floats at 48 kHz. The mixer in Blood keeps a short queue filled. */
int32_t plat_sound_open(void) {
    if (!SDL_InitSubSystem(SDL_INIT_AUDIO)) return 0;
    SDL_AudioSpec s = {SDL_AUDIO_F32, 2, 48000};
    snd = SDL_OpenAudioDeviceStream(SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK, &s, NULL, NULL);
    if (snd) SDL_ResumeAudioStreamDevice(snd);
    return snd != NULL;
}
int32_t plat_sound_queued(void) { return snd ? SDL_GetAudioStreamQueued(snd) / 8 : 0; }
void plat_sound_push(const float *d, size_t n) { if (snd) SDL_PutAudioStreamData(snd, d, (int)(n * 4)); }
/* An OGG file as interleaved floats. With no room to write it answers how many floats it holds. */
uint64_t ogg_read(const uint8_t *file, size_t n, float *out, size_t cap, uint32_t *rate, uint32_t *channels) {
    int err = 0; stb_vorbis *v = stb_vorbis_open_memory(file, (int)n, &err, NULL); if (!v) return 0;
    stb_vorbis_info i = stb_vorbis_get_info(v); *rate = i.sample_rate; *channels = i.channels;
    uint64_t total = (uint64_t)stb_vorbis_stream_length_in_samples(v) * i.channels;
    if (cap >= total) { size_t at = 0; int got; while (at < total && (got = stb_vorbis_get_samples_float_interleaved(v, i.channels, out + at, (int)(total - at))) > 0) at += (size_t)got * i.channels; total = at; }
    stb_vorbis_close(v); return total;
}
/* How high the letters reach over their line and how tall a line is, in parts of the size. */
void font_face(const uint8_t *font, size_t n, float *out, size_t no) {
    stbtt_fontinfo f; if (!stbtt_InitFont(&f, font, stbtt_GetFontOffsetForIndex(font, 0))) return;
    int up, down, gap; stbtt_GetFontVMetrics(&f, &up, &down, &gap); float s = stbtt_ScaleForMappingEmToPixels(&f, 1);
    out[0] = up * s; out[1] = (up - down + gap) * s;
}
/* One letter as a distance field. box: width, height, left, top, step to the next letter (times 64). */
int32_t font_glyph(const uint8_t *font, size_t n, uint32_t letter, float px, int32_t pad_px, uint8_t *out, size_t cap, int32_t *box, size_t nb) {
    stbtt_fontinfo f; if (!stbtt_InitFont(&f, font, stbtt_GetFontOffsetForIndex(font, 0))) return 0;
    float s = stbtt_ScaleForMappingEmToPixels(&f, px); int w = 0, h = 0, x = 0, y = 0, adv, lsb; stbtt_GetCodepointHMetrics(&f, letter, &adv, &lsb);
    unsigned char *d = stbtt_GetCodepointSDF(&f, s, letter, pad_px, 128, 128.f / pad_px, &w, &h, &x, &y);
    box[0] = w; box[1] = h; box[2] = x; box[3] = y; box[4] = (int)(adv * s * 64);
    if (d) { if ((size_t)w * h <= cap) memcpy(out, d, (size_t)w * h); stbtt_FreeSDF(d, NULL); }
    return 1;
}
