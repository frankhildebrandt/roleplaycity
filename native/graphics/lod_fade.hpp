#pragma once
#include <algorithm>

namespace rpc {
// Stagger the expensive pairs of draws. Outside a transition only one level is drawn.
struct LodFade {
    float tufts, lashes, tips, backing, head, skin, clothes;
    float teeth = 0;
    float hair = 0;
    bool compactShadow = false;

    static float curve(float metres, float begin, float end) {
        const float t = std::clamp((metres - begin) / (end - begin), 0.0f, 1.0f);
        return t * t * (3 - 2 * t);
    }
    explicit LodFade(float metres, unsigned actor = 0, bool reference = false)
        : tufts(curve(metres, 6, 8)), lashes(curve(metres, 5, 8)), tips(curve(metres, 24, 30)),
          backing(curve(metres, 26, 31)), head(curve(metres, 26, 29)), skin(curve(metres, 29, 31)),
          clothes(curve(metres, 31, 34)) {
        // Unnumbered studio models retain fixed distances for reference shots.
        if (!actor) return;
        if (!reference) {
            teeth = curve(metres, 12, 16);
            tips = curve(metres, 14, 20);
        }
        // Multiplicative spacing distributes consecutive actor IDs across the whole interval.
        const float phase = float((actor * 2654435769u) >> 16) / 65536.0f;
        const float face = (reference ? 23 : 15) + phase * 4.5f;
        const float body = (reference ? 27 : 19) + phase * 2.5f;
        const float garment = (reference ? 29 : 21) + phase * 3.5f;
        head = curve(metres, face, face + 1.5f);
        skin = curve(metres, body, body + 1.5f);
        clothes = curve(metres, garment, garment + 1.5f);
        if (!reference) {
            compactShadow = metres >= 16 + phase * 4;
            hair = clothes;
        }
        backing = curve(metres, garment - 5, garment);
    }
};
} // namespace rpc
