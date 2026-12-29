#pragma once

#include "ink_wrap_fixture.hpp"
#include "graphics/ink_art.hpp"
#include <cstring>

namespace fixture {
// Exercise all five full banks and each of the four reserved values in the second digit.
inline void validateCodec() {
    Layer layer;
    for (int id = 1; id <= designs; ++id) {
        const int limit = id < 165 ? 350 : 1000;
        const bool repeat = std::find(bands.begin(), bands.end(), id) != bands.end();
        for (int dye = 0; dye <= 11; ++dye) {
            const bool valid = layer.decode(code(id, 1, 0, limit, 359, dye));
            check(valid == (dye >= 1 && dye <= 10), "Invalid dye bank");
            if (valid) check(layer.motif == id - 1 && layer.dye == dye && !layer.wrap, "Wrong motif or dye");
        }
        check(!layer.decode(code(id, 1, 0, limit + 1, 0)), "Oversized layer accepted");
        check(layer.decode(code(id, 2, 0, 12, 0)) && !layer.decode(code(id, 2, 0, 11, 0)),
              "Lower size limit");
        for (int angle : {360, 511, 512, 871, 872, 4095}) {
            const bool valid = layer.decode(code(id, 2, 0, 100, angle));
            check(valid == (repeat && (angle == 512 || angle == 871)), "Invalid band flag or angle");
            if (valid)
                check(layer.wrap && std::abs(layer.angle * RAD2DEG - (angle - 512)) < 0.001f,
                      "Wrong rotation");
        }
    }
    for (int id = 321; id <= 384; ++id)
        for (int dye = 0; dye <= 3; ++dye)
            check(!layer.decode(code(id, 1, 0, 150, 0, dye)), "Reserved motif");
    for (int body : {1, 2}) {
        const int count = triangleCount(body);
        check(layer.decode(code(designs, body, count - 1, 1000, 0, 10, 4094, 1)), "Last face");
        check(!layer.decode(code(designs, body, count, 350, 0)), "Unknown face");
        check(!layer.decode(code(69, body, 1, 250, 512, 9, 2048, 2048)), "Invalid barycentric position");
    }
    check(!layer.decode(code(69, 0, 1, 250, 512)) && !layer.decode(code(69, 3, 1, 250, 512)), "Unknown body");
    InkCanvas batch;
    check(!batch.append(code(69, 1, 10, 175, 512) + code(264, 1, 10, 175, 512)) && !batch.touches(7),
          "Partially applied invalid batch");
}

// Test the full set of levels without relying on the production mip builder for the expected sums.
inline void checkLevels(int id, bool wrap, const Color* first, int pitch) {
    const auto& art = Artwork::get(id - 1, wrap);
    const int width = wrap ? 224 : 256;
    int total = 0;
    for (int y = 0; y < 256; ++y) {
        for (int x = 0; x < width; ++x) {
            auto expected = first[y * pitch + x];
            total += expected.a;
            if ((x + 3 * y) % 17 != 0) continue;
            const Vector2 p{(x + 0.5f) / width, (y + 0.5f) / 256};
            const auto ink = art.sample(9, p, 0);
            check(ink.a == expected.a, "Wrong source tile");
            if (id > 32) {
                auto pigment = [&](int v) { return uint8_t((v * expected.a + 127) / 255); };
                check(ink.r == pigment(expected.r) && ink.g == pigment(expected.g) &&
                          ink.b == pigment(expected.b),
                      "Premultiplied pigment mismatch");
                auto grey = art.sample(10, p, 0);
                check(grey.r == grey.g && grey.g == grey.b && grey.a == ink.a, "Monochrome mismatch");
            }
        }
    }
    check(total > 0, "Empty motif");
    for (int level = 0; level < 8; ++level) {
        const int w = (width + (1 << level) - 1) >> level, h = 256 >> level;
        int sum = 0;
        for (int y = 0; y < h; ++y) {
            for (int x = 0; x < w; ++x)
                sum += art.sample(9, {(x + 0.5f) / w, (y + 0.5f) / h}, level).a;
            if (!wrap) continue;
            const auto join = art.sample(9, {0, (y + 0.5f) / h}, level);
            for (float turn : {-17.0f, -1.0f, 1.0f, 9.0f}) {
                const auto next = art.sample(9, {turn, (y + 0.5f) / h}, level);
                check(std::memcmp(&next, &join, sizeof(Color)) == 0, "Mip changes across the band seam");
            }
        }
        const float delta = float(sum) / (w * h) - float(total) / (width * 256);
        check(std::abs(delta) <= level + 0.01f, "Filter read outside the design");
    }
}

inline void catalogue() {
    struct Sheet {
        const char* name;
        int first, count;
    };
    for (Sheet sheet : {Sheet{"flash", 1, 32}, {"nocturne", 33, 32}, {"atelier", 65, 100},
                        {"abgrund", 165, 100}, {"schicht", 265, 32}, {"betrieb", 297, 12},
                        {"revier", 309, 12}}) {
        const auto file = std::string("assets/characters/ink/") + sheet.name + ".png";
        rpc::MeshImage source(LoadImage(file.c_str()));
        const auto& image = source.image;
        check(image.data && image.width == 2048 && image.height == (sheet.count + 7) / 8 * 256, "Sheet size");
        for (int i = 0; i < sheet.count; ++i) {
            const auto* start = static_cast<const Color*>(image.data) + (i / 8 * image.width + i % 8) * 256;
            const int id = sheet.first + i;
            checkLevels(id, false, start, image.width);
            if (std::find(bands.begin(), bands.end(), id) != bands.end())
                checkLevels(id, true, start + 16, image.width);
        }
    }
}
} // namespace fixture
