#pragma once

#include "gpu/bloom.hpp"
#include "gpu/shafts.hpp"
#include "graphics/film_settings.hpp"
#include "graphics/grade.hpp"

namespace rpc::gpu {
// Collects the light of a scene and develops it into the display values that the lens expects.
class Film {
  public:
    Film() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    void configure(const FilmSettings& next);
    bool wantsBeams() const { return settings.shafts && scene; }
    void grade(const Grade& next) { mood = next; }
    void resize(Uint32 width, Uint32 height);
    // The scene draws here instead of on display values. Without hdr there is no such target.
    SDL_GPUTexture* light() const { return settings.hdr ? scene.get() : nullptr; }
    void develop(SDL_GPUTexture* output, const Sight& sight) const;

  private:
    struct alignas(16) Draw {
        Grade grade;
        float bloom = 0;
        Vector2 depth{};
    };

    FilmSettings settings;
    Grade mood;
    ScreenPass print;
    Bloom bloom;
    Shafts shafts;
    SamplerHandle linear, nearest;
    TextureHandle scene;
    Uint32 w{}, h{};
};
} // namespace rpc::gpu
