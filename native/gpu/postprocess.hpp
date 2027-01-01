#pragma once

#include <raylib.h>

#include "gpu/bokeh.hpp"
#include "gpu/darkroom.hpp"
#include "gpu/display.hpp"
#include "gpu/film.hpp"
#include "gpu/rangefinder.hpp"
#include "gpu/smaa.hpp"
#include "gpu/targets.hpp"
#include "gpu/temporal.hpp"
#include "graphics/antialias.hpp"
#include "graphics/hot_air.hpp"
#include "graphics/post_camera.hpp"
#include "graphics/trance.hpp"

#include <algorithm>
#include <functional>
#include <optional>
#include <string>
#include <utility>
#include <vector>

namespace rpc::gpu {
class PostProcess {
  public:
    PostProcess() = default;
    PostProcess(const PostProcess&) = delete;
    PostProcess& operator=(const PostProcess&) = delete;

    bool setup(const std::string& fragment, const std::function<void()>& redraw);
    void configure(const FilmSettings& settings) { film.configure(settings); }
    void antialias(Antialias wanted) { edges = wanted; }
    void resolution(float share) { scale = std::clamp(share, 0.5f, 2.0f); }
    // The picture collects several frames, so the scene has to shift by this much and record its motion.
    bool collectsFrames() const { return active && edges == Antialias::taa; }
    Vector2 jitter() { return temporal.advance(size.w, size.h); }
    bool wantsBeams() const { return film.wantsBeams(); }
    void grade(const Look& look) { film.grade(look); }
    // The picture of the last frame for smooth surfaces, or nothing after a cut.
    SDL_GPUTexture* echo() { return active ? film.echo().recall() : nullptr; }
    void trance(const Trance& seen) { altered = seen; }
    // The radius of a real lens for the next frame, see Bokeh::Lens.
    void aperture(float radius) { opened = radius; }
    // Measures the next frame.
    Rangefinder& range() { return rangefinder; }
    // Develop the next frame as a photograph, or as a part of one.
    void develop(const Plate& plate, const Proof& proof) { ordered = {plate, proof}; }
    // Columns of hot air for the next frame. The air above the ground comes with the frame.
    void heat(std::vector<HotAir> columns) { rising = std::move(columns); }
    bool begin(float motion, float blur, float focus, int quality, float seconds);
    SDL_GPUTexture* target() const {
        if (!active) return nullptr;
        return film.light() ? film.light() : color.get();
    }
    // The size of target(), or of the canvas without one.
    Extent extent() const { return active ? size : Extent{width(), height()}; }
    // The scene has to use the pipelines of this format.
    bool collectsLight() const { return active && film.light(); }
    // Borrow the world's stored, sampleable textures only until finish().
    void surfaces(const Surfaces& seen) {
        if (active) scenery = seen;
    }
    // The camera of this frame, or nothing in menus and studios.
    std::optional<PostCamera> lens() const { return hasCamera ? current : std::nullopt; }
    void camera(Vector3 eye, Vector3 sun, Matrix view, Matrix projection);
    // The shutter must not blur from a camera that something else has replaced. Collected frames are not affected.
    void resetShutter() { previous.reset(); }
    void resetHistory() {
        resetShutter();
        temporal.reset();
        film.forget();
    }
    // The film needs the time of day, the weather and the light cones of the frame.
    void finish(const Frame& frame, Beams& beams, const Skyline& skyline);

  private:
    // What the lens itself does to edges. The other filters run before it.
    enum class Edges : Uint32 { keep, filter, sharpen };

    struct Order {
        Plate plate;
        Proof proof;
    };

    struct Program {
        ScreenPass lens, still;
        SamplerHandle linear, nearest;
    };

    // The std140 block packs the ray count into the last word of the light vector.
    struct alignas(16) Draw {
        float16 cameraProjection, previousClip;
        Vector3 lens;
        alignas(16) Vector3 lightDirection;
        Sint32 rayCount;
        Edges edges = Edges::keep;
        Uint32 lightBlur = 0, entranced = 0, glowing = 0;
        alignas(16) Trance trance;
        Vector3 right;
        float heat;
        Vector3 up;
        float eyeAbove;
        Vector3 forward;
        float phase;
        alignas(16) HotAirView rising;

        // Whether nothing but the edges changes, see shaders/post.glsl.
        bool still() const {
            return lens.x <= 0 && !rayCount && !entranced && heat <= 0 && !rising.count;
        }
    };

    // Light beyond white needs finer steps just below it than eight bits have.
    void print(SDL_GPUTextureFormat format);
    bool resize(Extent wanted, bool blurred);
    // Blur what is out of focus. The edges follow, so they also smooth the rim of a sharp figure.
    SDL_GPUTexture* focused(const Surfaces& seen);
    // The sheet that the darkroom develops, or the canvas itself.
    SDL_GPUTexture* sheet();
    void show(SDL_GPUTexture* written, const Surfaces& seen);
    // Return the finished picture without jagged edges.
    SDL_GPUTexture* smoothed(SDL_GPUTexture* picture, const Surfaces& seen);
    void develop(const Frame& frame, Beams& beams, const Skyline& skyline, const Surfaces& seen);
    // Tell the lens where hot air bends the picture. Without a camera it stays still.
    void warm(const Frame& frame);
    bool render(SDL_GPUTexture* output, SDL_GPUTexture* picture, const Surfaces& seen) const;

    Program program;
    Film film;
    Bokeh bokeh;
    Darkroom darkroom;
    Rangefinder rangefinder;
    Smaa smaa;
    Temporal temporal;
    Antialias edges = Antialias::fxaa;
    TextureHandle color;
    SDL_GPUTextureFormat tones{};
    Extent size{};
    float scale = 1;
    Surfaces scenery;
    std::optional<PostCamera> previous, current;
    Draw draw{};
    Contacts contacts;
    std::optional<Trance> altered;
    std::optional<Order> ordered, order;
    float opened{}, radius{};
    std::vector<HotAir> rising;
    float dt{};
    bool active{}, hasCamera{};
};
} // namespace rpc::gpu
