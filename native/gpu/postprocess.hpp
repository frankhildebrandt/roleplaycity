#pragma once

#include <raylib.h>

#include "gpu/film.hpp"
#include "graphics/post_camera.hpp"
#include "graphics/trance.hpp"

#include <optional>
#include <string>

namespace rpc::gpu {
class PostProcess {
  public:
    PostProcess() = default;
    PostProcess(const PostProcess&) = delete;
    PostProcess& operator=(const PostProcess&) = delete;

    bool setup(const std::string& fragment);
    void configure(const FilmSettings& settings) { film.configure(settings); }
    bool wantsBeams() const { return film.wantsBeams(); }
    void grade(const Look& look) { film.grade(look); }
    void trance(const Trance& seen) { altered = seen; }
    // A single-sample world always needs FXAA, even with motion, focus blur and contacts off.
    bool begin(float motion, float blur, float focus, int quality, float seconds);
    SDL_GPUTexture* target() const {
        if (!active) return nullptr;
        return film.light() ? film.light() : color.get();
    }
    // The scene has to use the pipelines of this format.
    bool collectsLight() const { return active && film.light(); }
    // Borrow the world's stored, sampleable depth only until finish().
    void depth(SDL_GPUTexture* texture) {
        if (active) depthMap = texture;
    }
    void camera(Vector3 eye, Vector3 sun, Matrix view, Matrix projection);
    void resetHistory() { previous.reset(); }
    // The film needs the time of day, the weather and the light cones of the frame.
    void finish(const Frame& frame, Beams& beams);

  private:
    struct Program {
        ScreenPass lens;
        SamplerHandle linear, nearest;
    };

    // The std140 block packs the ray count into the last word of the light vector.
    struct alignas(16) Draw {
        float16 cameraProjection, previousClip;
        Vector3 lens;
        alignas(16) Vector3 lightDirection;
        Sint32 rayCount;
        Uint32 antialias = 1, lightBlur = 0, entranced = 0;
        alignas(16) Trance trance;
    };

    bool resize(Uint32 w, Uint32 h);
    void develop(const Frame& frame, Beams& beams, SDL_GPUTexture* depth);
    bool render(SDL_GPUTexture* output, SDL_GPUTexture* depth) const;

    Program program;
    Film film;
    TextureHandle color;
    Uint32 targetWidth{}, targetHeight{};
    SDL_GPUTexture* depthMap{};
    std::optional<PostCamera> previous, current;
    Draw draw{};
    Contacts contacts;
    std::optional<Trance> altered;
    float dt{};
    bool active{}, hasCamera{};
};
} // namespace rpc::gpu
