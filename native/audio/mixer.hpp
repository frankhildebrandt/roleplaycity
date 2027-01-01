#pragma once

#include "frame.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <span>
#include <vector>

namespace rpc {
// The audio callback owns the playheads. No disk reads, Lua calls or allocations occur in mix().
class Mixer {
  public:
    static constexpr int sourceRate = sampleRate / 2;

    int add(std::span<const int16_t> pcm) {
        if (pcm.empty()) return 0;
        clips.emplace_back(pcm.begin(), pcm.end());
        return static_cast<int>(clips.size());
    }

    void clear() {
        loops = {};
        shots = {};
    }

    // Keep nearby sounds intelligible when a crowd takes a step together.
    bool play(int clip, float gain, float pan, float pitch) {
        if (!valid(clip, gain, pan, pitch) || gain <= 0) return false;
        Voice* slot = &shots.front();
        for (auto& v : shots) {
            if (!v.clip) {
                slot = &v;
                break;
            }
            if (v.left + v.right < slot->left + slot->right) slot = &v;
        }
        Voice next{clip};
        next.target(gain, pan, pitch);
        if (slot->clip && slot->left + slot->right >= next.left + next.right) return false;
        *slot = next;
        return true;
    }

    // Slot numbers belong to persistent sound sources, independent of their position in the mix.
    bool loop(int slot, int clip, float gain, float pan, float pitch) {
        if (slot < 1 || slot > static_cast<int>(loops.size()) || !valid(clip, gain, pan, pitch)) return false;
        auto& v = loops[slot - 1];
        if (gain <= 0 && !v.clip) return true;
        if (v.clip != clip) v = Voice{clip};
        v.target(gain, pan, pitch, true);
        return true;
    }

    void mix(std::span<int16_t> stereo) {
        std::array<float, frameSamples * 2> buffer;
        while (!stereo.empty()) {
            auto n = std::min(stereo.size(), buffer.size());
            auto block = std::span(buffer.data(), n);
            std::fill(block.begin(), block.end(), 0.0f);
            for (auto& v : loops)
                if (v.clip) render(v, block, true);
            for (auto& v : shots)
                if (v.clip) render(v, block, false);
            std::transform(block.begin(), block.end(), stereo.begin(), limit);
            stereo = stereo.subspan(n);
        }
    }

  private:
    struct Voice {
        int clip{};
        double phase{};
        float left{}, right{}, speed{}, toLeft{}, toRight{}, toSpeed{};
        float dl{}, dr{}, ds{};
        int ramp{};

        // Equal power panning. Ease loops over 50 ms, even if the frame rate varies.
        void target(float gain, float pan, float pitch, bool fade = false) {
            gain = std::clamp(gain, 0.0f, 1.0f);
            pan = std::clamp(pan, -1.0f, 1.0f);
            const float l = gain * std::sqrt(0.5f * (1 - pan));
            const float r = gain * std::sqrt(0.5f * (1 + pan));
            const float step = std::clamp(pitch, 0.5f, 2.0f) * sourceRate / sampleRate;
            if (l == toLeft && r == toRight && step == toSpeed) return;
            toLeft = l;
            toRight = r;
            toSpeed = step;
            if (!speed) speed = step;
            if (!fade) {
                left = l;
                right = r;
                return;
            }
            ramp = sampleRate / 20;
            dl = (l - left) / ramp;
            dr = (r - right) / ramp;
            ds = (step - speed) / ramp;
        }

        void advance() {
            if (!ramp) return;
            if (--ramp) {
                left += dl;
                right += dr;
                speed += ds;
            } else {
                left = toLeft;
                right = toRight;
                speed = toSpeed;
                if (!left && !right) clip = 0;
            }
        }
    };

    bool valid(int id, float gain, float pan, float pitch) const {
        return id > 0 && id <= static_cast<int>(clips.size()) && std::isfinite(gain) &&
               std::isfinite(pan) && std::isfinite(pitch);
    }

    // Soft knee above 75% preserves headroom for speech on the other stream.
    static int16_t limit(float sample) {
        const float peak = std::abs(sample);
        if (peak <= 24576) return static_cast<int16_t>(sample);
        const float extra = peak - 24576;
        return static_cast<int16_t>(std::copysign(24576 + 8191 * extra / (8191 + extra), sample));
    }

    void render(Voice& voice, std::span<float> out, bool looped) const {
        const auto& pcm = clips[voice.clip - 1];
        for (size_t i = 0; i + 1 < out.size(); i += 2) {
            size_t index = static_cast<size_t>(voice.phase);
            float a = pcm[index];
            float b = index + 1 < pcm.size() ? pcm[index + 1] : looped ? pcm.front() : 0;
            float sample = a + (b - a) * static_cast<float>(voice.phase - index);
            out[i] += sample * voice.left;
            out[i + 1] += sample * voice.right;
            voice.phase += voice.speed;
            if (voice.phase >= pcm.size()) {
                if (!looped) {
                    voice.clip = 0;
                    return;
                }
                voice.phase -= pcm.size();
            }
            voice.advance();
            if (!voice.clip) return;
        }
    }

    std::array<Voice, 51> loops{};
    std::array<Voice, 24> shots{};
    std::vector<std::vector<int16_t>> clips;
};
} // namespace rpc
