#pragma once

#include "post_camera.hpp"
#include "post_target.hpp"
#include "proof.hpp"

#include <optional>
#include <string>

namespace rpc {
// Develops a single frame in the reference renderer, which neither collects frames nor light.
class ProofPrint {
  public:
    explicit ProofPrint(const std::string& fragment) : shader(LoadShaderFromMemory(nullptr, fragment.c_str())) {}
    ProofPrint(const ProofPrint&) = delete;
    ProofPrint& operator=(const ProofPrint&) = delete;
    ~ProofPrint() { UnloadShader(shader); }

    void begin() { open = sheet.begin(GetRenderWidth(), GetRenderHeight()); }

    void finish(const Proof& proof, const std::optional<PostCamera>& camera, float focus, float aperture) {
        if (!open || !sheet.finish()) return;
        const auto set = [&](const char* name, const auto& value, int kind) {
            SetShaderValue(shader, GetShaderLocation(shader, name), &value, kind);
        };
        const auto scale = camera ? Vector2{camera->projection.m14 / 2, (camera->projection.m10 - 1) / 2} : Vector2{};
        set("balance", proof.balance, SHADER_UNIFORM_VEC3);
        set("vignette", proof.vignette, SHADER_UNIFORM_FLOAT);
        set("frame", proof.frame, SHADER_UNIFORM_VEC2);
        set("shift", proof.shift, SHADER_UNIFORM_VEC2);
        set("grain", proof.grain, SHADER_UNIFORM_FLOAT);
        set("peaking", camera && aperture > 0 && !sheet.needsAA() ? proof.peaking : 0.0f, SHADER_UNIFORM_FLOAT);
        set("depthScale", scale, SHADER_UNIFORM_VEC2);
        set("focus", focus, SHADER_UNIFORM_FLOAT);
        set("aperture", aperture, SHADER_UNIFORM_FLOAT);
        set("glowing", 0, SHADER_UNIFORM_INT);
        sheet.draw(shader, GetShaderLocation(shader, "depthMap"));
    }

  private:
    Shader shader;
    PostTarget sheet;
    bool open = false;
};
} // namespace rpc
