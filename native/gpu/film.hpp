#pragma once

#include "gpu/bloom.hpp"
#include "gpu/bounce.hpp"
#include "gpu/echo.hpp"
#include "gpu/iris.hpp"
#include "gpu/occlusion.hpp"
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
    // The format of the output. Throws std::runtime_error if the driver refuses it.
    void print(SDL_GPUTextureFormat format);
    bool wantsBeams() const { return settings.shafts && scene; }
    void grade(const Look& next) { look = next; }
    void resize(Uint32 width, Uint32 height);
    // The scene draws here instead of on display values. Without hdr there is no such target.
    SDL_GPUTexture* light() const { return settings.hdr ? scene.get() : nullptr; }
    // With occlusion the film also draws the contact shadows, otherwise the lens does.
    bool drawsContacts() const { return settings.occlusion && scene; }
    void develop(SDL_GPUTexture* output, const PostCamera& camera, const Sight& sight, const Contacts& contacts,
                 float seconds);
    // The next frame shows another place, so nothing of the last one counts for it.
    void forget() {
        memory.forget();
        iris.forget();
    }
    // What smooth surfaces of the next frame may mirror. The camera must have moved there without a cut.
    Echo& echo() { return memory; }

  private:
    struct alignas(16) Draw {
        Grade grade;
        float bloom = 0;
        Vector2 depth{};
        Uint32 cones = 0, occlusion = 0, bounce = 0, adapts = 0;
    };

    FilmSettings settings;
    Look look;
    ScreenPass press;
    Bloom bloom;
    Shafts shafts;
    Occlusion occlusion;
    Bounce bounce;
    Echo memory;
    Iris iris;
    SamplerHandle linear, nearest;
    TextureHandle scene;
    Uint32 w{}, h{};
};
} // namespace rpc::gpu
