#pragma once

#include "gpu/mesh_image.hpp"
#include "tattoos_data.hpp"
#include <stdexcept>
#include <string>
#include <vector>

namespace rpc::tattoos {
// The decoded, premultiplied level is shared between ordinary stamps and the cropped band.
class InkSheet {
    MeshImage source;
    int first;

  public:
    static constexpr int stride = 8 * cell;

    InkSheet(const char* path, int first, int rows) : source(LoadImage(path)), first(first) {
        const auto& image = source.image;
        if (!image.data || image.width != stride || image.height != rows * cell ||
            image.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8A8)
            throw std::runtime_error(std::string("Invalid tattoo sheet: ") + path);
        auto* pixels = static_cast<Color*>(image.data);
        for (int i = 0; i < image.width * image.height; ++i) {
            auto& c = pixels[i];
            auto premultiply = [&](int v) { return uint8_t((v * c.a + 127) / 255); };
            c = {premultiply(c.r), premultiply(c.g), premultiply(c.b), c.a};
        }
    }

    const Color* tile(int motif) const {
        const int index = motif - first;
        const auto* pixels = static_cast<const Color*>(source.image.data);
        return pixels + (index / 8 * stride + index % 8) * cell;
    }

    // Static initialization synchronizes the first use by a preview or a replay worker.
    static const Color* load(int motif) {
        if (motif < 32) {
            static const InkSheet flash("assets/characters/ink/flash.png", 0, 4);
            return flash.tile(motif);
        }
        if (motif < 64) {
            static const InkSheet nocturne("assets/characters/ink/nocturne.png", 32, 4);
            return nocturne.tile(motif);
        }
        if (motif < 164) {
            static const InkSheet atelier("assets/characters/ink/atelier.png", 64, 13);
            return atelier.tile(motif);
        }
        if (motif < 264) {
            static const InkSheet abgrund("assets/characters/ink/abgrund.png", 164, 13);
            return abgrund.tile(motif);
        }
        if (motif < 296) {
            static const InkSheet schicht("assets/characters/ink/schicht.png", 264, 4);
            return schicht.tile(motif);
        }
        if (motif < 308) {
            static const InkSheet betrieb("assets/characters/ink/betrieb.png", 296, 2);
            return betrieb.tile(motif);
        }
        static const InkSheet revier("assets/characters/ink/revier.png", 308, 2);
        return revier.tile(motif);
    }
};

// Line engravings need finer cells. One byte of coverage keeps the larger sheet small in memory,
// and only the designs in use are expanded to premultiplied ink.
class EngravedSheet {
    MeshImage source;

  public:
    static constexpr int first = 320, side = 512, rows = 8;
    static constexpr uint8_t ink = 8;

    explicit EngravedSheet(const char* path) : source(LoadImage(path)) {
        const auto& image = source.image;
        if (!image.data || image.width != 8 * side || image.height != rows * side ||
            image.format != PIXELFORMAT_UNCOMPRESSED_GRAYSCALE)
            throw std::runtime_error(std::string("Invalid tattoo sheet: ") + path);
    }

    static std::vector<Color> load(int motif, int inset) {
        static const EngravedSheet kupfer("assets/characters/ink/kupferstille.png");
        const int index = motif - first;
        const auto* pixels = static_cast<const uint8_t*>(kupfer.source.image.data) +
                             (index / 8 * 8 * side + index % 8) * side;
        std::vector<Color> tile;
        tile.reserve(side * (side - 2 * inset));
        for (int y = 0; y < side; ++y)
            for (int x = inset; x < side - inset; ++x) {
                const int a = pixels[y * 8 * side + x];
                const auto v = uint8_t((ink * a + 127) / 255);
                tile.push_back({v, v, v, uint8_t(a)});
            }
        return tile;
    }
};
} // namespace rpc::tattoos
