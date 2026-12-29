#pragma once

#include "color.hpp"
#include <array>
#include <raylib.h>
#include <sol/sol.hpp>
#include <stdexcept>
#ifdef RPC_GPU
#include "gpu/paint.hpp"
#endif

namespace rpc {
// One icon sheet supplies HUD sprites and depth-tested enamel signs.
class Tiles {
  public:
    Tiles(const std::string& path, int columns, int rows) : cols(columns), rows(rows) {
        if (cols < 1 || cols > 256 || rows < 1 || rows > 256) throw std::invalid_argument("Invalid tile grid");
        auto image = LoadImage(path.c_str());
        if (!IsImageValid(image)) throw std::runtime_error("Missing tile atlas: " + path);
        if (image.width % cols || image.height % rows) {
            UnloadImage(image);
            throw std::runtime_error("Uneven tile grid");
        }
#ifdef RPC_GPU
        ImageFormat(&image, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8);
        atlas = gpu::makeAtlas(image.width, image.height, static_cast<unsigned char*>(image.data));
#else
        atlas = LoadTextureFromImage(image);
        GenTextureMipmaps(&atlas);
        SetTextureFilter(atlas, TEXTURE_FILTER_TRILINEAR);
#endif
        UnloadImage(image);
    }
    Tiles(const Tiles&) = delete;
    Tiles& operator=(const Tiles&) = delete;

    ~Tiles() {
#ifdef RPC_GPU
        gpu::freeAtlas(atlas);
#else
        if (IsWindowReady()) UnloadTexture(atlas);
#endif
    }

    void draw(int index, float x, float y, float w, float h, uint32_t rgb) const {
        if (index < 1 || index > rows*cols || w <= 0 || h <= 0) return;
#ifdef RPC_GPU
        gpu::paint(quad(index,x,y,w,h,rgb), atlas, false, false);
#else
        const int col = (index-1) % cols, row = (index-1) / cols;
        const float width = static_cast<float>(atlas.width / cols), height = static_cast<float>(atlas.height / rows);
        DrawTexturePro(atlas, {col*width,row*height,width,height}, {x,y,w,h}, {}, 0, color(rgb));
#endif
    }

#ifdef RPC_GPU
    void sign(const gpu::Painter& painter, int index, Vector3 center, float w, float h, float yaw, uint32_t rgb) const {
        if (index < 1 || index > rows*cols || w <= 0 || h <= 0) return;
        auto vertices = quad(index,-w/2,-h/2,w,h,rgb);
        painter.sign(vertices, atlas, center, 1, yaw);
    }

#endif

  private:
    int cols, rows;
#ifdef RPC_GPU
    std::array<gpu::Ink, 6> quad(int index, float x, float y, float w, float h, uint32_t rgb) const {
        const int col = (index-1) % cols, row = (index-1) / cols;
        const float u = static_cast<float>(col)/cols, v = static_cast<float>(row)/rows;
        const float r = static_cast<float>(col+1)/cols, b = static_cast<float>(row+1)/rows;
        const auto tint = color(rgb);
        const gpu::Ink a{{x,y,0}, {u,v}, tint}, d{{x+w,y+h,0}, {r,b}, tint};
        return {{a, {{x,y+h,0}, {u,b}, tint}, d, a, d, {{x+w,y,0}, {r,v}, tint}}};
    }

    gpu::Atlas atlas{};
#else
    Texture2D atlas{};
#endif
};

inline auto bindTiles(sol::table& overlay) {
    auto tiles = overlay.new_usertype<Tiles>("Tiles", sol::constructors<Tiles(const std::string&,int,int)>());
    tiles.set_function("draw", &Tiles::draw);
    return tiles;
}
} // namespace rpc
