#pragma once

#include "gpu/pipelines.hpp"
#include "gpu/screen_pass.hpp"
#include "graphics/film_settings.hpp"

namespace rpc::gpu {
// Collects the light of a scene and develops it into the display values that the lens expects.
class Film {
  public:
    Film() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    void configure(const FilmSettings& next) { settings = next; }
    void resize(Uint32 width, Uint32 height);
    // The scene draws here instead of on display values. Without hdr there is no such target.
    SDL_GPUTexture* light() const { return settings.hdr ? scene.get() : nullptr; }
    void develop(SDL_GPUTexture* output) const;

  private:
    FilmSettings settings;
    ScreenPass print;
    SamplerHandle linear;
    TextureHandle scene;
    Uint32 w{}, h{};
};
} // namespace rpc::gpu
