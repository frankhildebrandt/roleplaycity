#include "photo.hpp"
#include "photo_codec.hpp"
#ifdef RPC_GPU
#include "gpu/display.hpp"
#include "gpu/swapchain.hpp"
#else
#include <rlgl.h>
#include <external/glad.h>
#endif

#include <algorithm>
#include <cmath>
#include <memory>

namespace rpc {
namespace {
// A live viewfinder copies only the square at the centre of the game's own colour target.
class Photo {
  public:
    Photo() = default;
    Photo(const Photo&) = delete;
    Photo& operator=(const Photo&) = delete;

    explicit Photo(std::string_view bytes) : live(false) {
        auto pixels = photo::decode(bytes);
        if (pixels.empty()) return;
#ifdef RPC_GPU
        atlas = gpu::makeAtlas(photo::edge, photo::edge, reinterpret_cast<unsigned char*>(pixels.data()));
#else
        texture = LoadTextureFromImage(
            {pixels.data(), photo::edge, photo::edge, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8});
        SetTextureFilter(texture, TEXTURE_FILTER_BILINEAR);
        SetTextureWrap(texture, TEXTURE_WRAP_CLAMP);
#endif
    }

    ~Photo() {
#ifdef RPC_GPU
        gpu::freeAtlas(atlas);
#else
        if (!IsWindowReady()) return;
        if (target.id)
            UnloadRenderTexture(target);
        else if (texture.id)
            UnloadTexture(texture);
#endif
    }

    bool frame(float zoom) {
        if (!live || !std::isfinite(zoom) || zoom < 1 || zoom > 3) return false;
#ifdef RPC_GPU
        if (!gpu::commands()) return false;
        const auto w = gpu::width(), h = gpu::height();
        const auto side = Uint32(std::min(w, h) / zoom);
        if (!side) return false;
        gpu::endFrame();
        if (!atlas) atlas = gpu::makeViewfinder(preview);
        SDL_GPUBlitInfo copy{};
        copy.source = {gpu::canvas(), 0, 0, (w - side) / 2, (h - side) / 2, side, side};
        copy.destination = {gpu::atlasTexture(atlas), 0, 0, 0, 0, preview, preview};
        copy.load_op = SDL_GPU_LOADOP_DONT_CARE;
        copy.filter = SDL_GPU_FILTER_LINEAR;
        copy.cycle = true;
        SDL_BlitGPUTexture(gpu::commands(), &copy);
        return true;
#else
        if (!IsWindowReady()) return false;
        const int w = GetRenderWidth(), h = GetRenderHeight();
        const int side = int(std::min(w, h) / zoom);
        if (side < 1 || side > 8192) return false;
        rlDrawRenderBatchActive();
        if (texture.width != side) {
            if (target.id) UnloadRenderTexture(target);
            target = LoadRenderTexture(side, side);
            texture = target.texture;
            SetTextureFilter(texture, TEXTURE_FILTER_BILINEAR);
        }
        if (!target.id || !texture.id) return false;
        const int left = (w - side) / 2, bottom = (h - side) / 2;
        rlCheckErrors();
        rlBindFramebuffer(RL_DRAW_FRAMEBUFFER, target.id);
        rlBlitFramebuffer(left, bottom, left + side, bottom + side, 0, 0, side, side, GL_COLOR_BUFFER_BIT);
        rlDisableFramebuffer();
        return glGetError() == GL_NO_ERROR;
#endif
    }

    // The shutter is the only route from a live preview to CPU memory.
    std::string capture() const {
        if (!live) return {};
#ifdef RPC_GPU
        return atlas ? gpu::readPhoto(gpu::atlasTexture(atlas), preview) : std::string{};
#else
        if (!texture.id) return {};
        auto image = LoadImageFromTexture(texture);
        auto bytes = photo::encode(static_cast<const Color*>(image.data), image.width, true);
        UnloadImage(image);
        return bytes;
#endif
    }

    void draw(float x, float y, float side) const {
        if (side <= 0) return;
#ifdef RPC_GPU
        if (!atlas) return;
        const auto right = x + side, bottom = y + side;
        const gpu::Ink a{{x, y, 0}, {0, 0}, WHITE}, c{{right, bottom, 0}, {1, 1}, WHITE};
        gpu::Ink vertices[]{a, {{x, bottom, 0}, {0, 1}, WHITE}, c, a, c, {{right, y, 0}, {1, 0}, WHITE}};
        painter->screen(vertices, atlas);
#else
        if (!texture.id) return;
        const auto width = float(texture.width);
        DrawTexturePro(texture, {0, 0, width, live ? -width : width}, {x, y, side, side}, {}, 0, WHITE);
#endif
    }

#ifdef RPC_GPU
    std::shared_ptr<gpu::Painter> painter;
#endif

  private:
    bool live = true;
#ifdef RPC_GPU
    static constexpr Uint32 preview = photo::edge * 3;
    gpu::Atlas atlas{};
#else
    Texture2D texture{};
    RenderTexture2D target{};
#endif
};
} // namespace

#ifdef RPC_GPU
void bindPhoto(sol::table& overlay, const std::shared_ptr<gpu::Painter>& painter) {
    auto make = [painter](sol::optional<std::string_view> bytes) {
        auto picture = bytes ? std::make_unique<Photo>(*bytes) : std::make_unique<Photo>();
        picture->painter = painter;
        return picture;
    };
    auto photo = overlay.new_usertype<Photo>("Photo", sol::factories(make));
#else
void bindPhoto(sol::table& overlay) {
    auto photo = overlay.new_usertype<Photo>("Photo", sol::constructors<Photo(), Photo(std::string_view)>());
#endif
    photo.set_function("frame", &Photo::frame);
    photo.set_function("capture", &Photo::capture);
    photo.set_function("draw", &Photo::draw);
}
} // namespace rpc
