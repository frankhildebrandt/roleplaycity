#pragma once

#include "program.hpp"

namespace rpc {
// Soft balls of light around the lamps in the open. The shader reads them from the shared lamp block.
class Halos {
  public:
    Halos(const std::string& vertex, const std::string& fragment) : program(vertex, fragment) {
        glGenVertexArrays(1, &corners);
    }
    Halos(const Halos&) = delete;
    Halos& operator=(const Halos&) = delete;
    ~Halos() { glDeleteVertexArrays(1, &corners); }

    // Walls hide a halo, but halos do not hide each other. The blending never clips to white.
    void draw(int lamps) const {
        if (!lamps) return;
        rlDrawRenderBatchActive();
        rlSetBlendFactors(GL_ONE, GL_ONE_MINUS_SRC_COLOR, GL_FUNC_ADD);
        BeginBlendMode(BLEND_CUSTOM);
        rlDisableDepthMask();
        rlDisableBackfaceCulling();
        glUseProgram(program.shader().id);
        glBindVertexArray(corners);
        glDrawArraysInstanced(GL_TRIANGLE_STRIP, 0, 4, lamps);
        glBindVertexArray(0);
        glUseProgram(0);
        rlEnableBackfaceCulling();
        rlEnableDepthMask();
        EndBlendMode();
    }

  private:
    Program program;
    unsigned int corners = 0;
};
} // namespace rpc
