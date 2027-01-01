#pragma once

#include <algorithm>
#include <cmath>
#include <string>
#include <string_view>
#include <utility>

namespace rpc::sync {
struct Pose {
    int x, z, yaw, speed;
    std::string name, extra, full;
};

// A walking step takes one slot byte and a pair of signed 12-bit displacements in millimetres.
class Delta {
    static constexpr size_t spliced = 255;
    int count = 0;
    std::string bytes;

    void byte(size_t n) { bytes.push_back(static_cast<char>(n & 255)); }
    void word(unsigned n) {
        byte(n);
        byte(n >> 8);
    }

    // Only the middle changes when e.g. a gesture starts in front of a long appearance string.
    void splice(std::string_view old, std::string_view now) {
        size_t left = 0, right = 0;
        const auto limit = std::min(old.size(), now.size());
        while (left < limit && old[left] == now[left]) ++left;
        while (right < limit - left && old[old.size() - right - 1] == now[now.size() - right - 1]) ++right;
        auto middle = now.substr(left, now.size() - left - right);
        byte(left);
        byte(right);
        byte(middle.size());
        bytes.append(middle);
    }

  public:
    // Return false for a new identity, a distant teleport or a value requiring a full row.
    bool append(unsigned slot, const Pose& now, const Pose& old) {
        const int x = now.x - old.x, z = now.z - old.z, yaw = now.yaw - old.yaw;
        const int range = std::max(std::abs(x), std::abs(z));
        if (now.extra != old.extra && std::max(now.extra.size(), old.extra.size()) > spliced) return false;
        if (range > 32767 || now.speed > 65535 || slot > 128 || now.name != old.name) return false;
        int flags = range > 2047 ? 2 : range > 0;
        if (yaw) flags |= std::abs(yaw) > 127 ? 8 : 4;
        if (now.speed != old.speed) flags |= now.speed <= 12750 && now.speed % 50 == 0 ? 64 : 16;
        if (now.extra != old.extra) flags |= 32;
        if (!flags) return true;
        if (count == 0) bytes.assign(2, '\0');
        ++count;
        byte((slot - 1) | (flags == 1 ? 0 : 128));
        if (flags != 1) byte(flags);
        if (flags & 1) {
            byte(x);
            byte(((static_cast<unsigned>(x) >> 8) & 15) | (static_cast<unsigned>(z) << 4));
            byte(static_cast<unsigned>(z) >> 4);
        }
        if (flags & 2) {
            word(x);
            word(z);
        }
        if (flags & 4) byte(yaw);
        if (flags & 8) word(now.yaw);
        if (flags & 16) word(now.speed);
        if (flags & 64) byte(now.speed / 50);
        if (flags & 32) splice(old.extra, now.extra);
        return true;
    }

    std::string finish() {
        if (count) bytes[1] = static_cast<char>(count);
        return std::move(bytes);
    }
};
} // namespace rpc::sync
