#pragma once

#include "ink_mesh.hpp"
#include <raymath.h>

namespace rpc::tattoos {
constexpr int designs = 380;
constexpr int block = 320; // The second digit holds five full banks. Later IDs count in the angle pair.
constexpr int layerBytes = 14;

// IDs in the catalogue start at one. Only these designs have a prepared horizontal join.
constexpr bool canWrap(int motif) {
    const int id = motif + 1;
    return id == 65 || id == 69 || id == 122 || id == 127 || id == 131 || id == 132 ||
           (id >= 235 && id <= 244) || (id >= 341 && id <= 348);
}

struct Layer {
    int motif, dye, body, strength, face;
    float size, angle, u, v;
    bool wrap;

    // The first bank retains the exact 14-byte representation of the original 64 designs.
    bool decode(std::string_view code) {
        constexpr std::string_view alphabet =
            "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
        if (code.size() != layerBytes) return false;
        int n[layerBytes];
        for (int i = 0; i < layerBytes; ++i) {
            auto digit = alphabet.find(code[i]);
            if (digit == alphabet.npos) return false;
            n[i] = int(digit);
        }
        auto pair = [&](int i) { return n[i] * 64 + n[i + 1]; };
        if (n[1] >= 60) return false;
        const int turn = pair(4) % 1024;
        motif = n[0] + 64 * (n[1] / 12) + block * (pair(4) / 1024);
        dye = n[1] % 12;
        body = n[6] % 3;
        strength = 100 - 5 * (n[6] / 3);
        face = n[7] * 4096 + pair(8);
        wrap = turn >= 512;
        const int degrees = turn - (wrap ? 512 : 0);
        size = pair(2) * 0.001f;
        angle = degrees * DEG2RAD;
        u = pair(10) / 4095.0f;
        v = pair(12) / 4095.0f;
        return motif < designs && dye >= 1 && dye <= 10 && pair(2) >= 12 &&
               pair(2) <= (motif < 164 ? 350 : 1000) && degrees < 360 && (!wrap || canWrap(motif)) &&
               body != 0 && strength >= 5 && face < triangleCount(body) && pair(10) + pair(12) <= 4095;
    }
};
} // namespace rpc::tattoos
