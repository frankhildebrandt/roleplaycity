#include "materials.hpp"

namespace {
constexpr int layers = 15;
constexpr float anisotropy = 6;
constexpr GLenum anisotropyLimit = 0x84FE;
constexpr std::array<int, 2> units{rpc::materialUnit, rpc::reliefUnit};
} // namespace

namespace rpc {
Materials::Materials(const std::string& vertex, const std::string& fragment)
    : program(vertex, fragment), layer(program.uniform("layer")), width(program.uniform("side")) {
    glGenTextures(2, maps.data());
    glGenFramebuffers(1, &framebuffer);
    glGenVertexArrays(1, &triangle);
}

Materials::~Materials() {
    glDeleteVertexArrays(1, &triangle);
    glDeleteFramebuffers(1, &framebuffer);
    glDeleteTextures(2, maps.data());
}

// Recipes write display values. The sRGB format lets the filter average them as light.
void Materials::allocate(Map map) const {
    glActiveTexture(GL_TEXTURE0 + units[map]);
    glBindTexture(GL_TEXTURE_2D_ARRAY, maps[map]);
    glTexImage3D(GL_TEXTURE_2D_ARRAY, 0, map == color ? GL_SRGB8_ALPHA8 : GL_RGBA8, size, size, layers, 0, GL_RGBA,
                 GL_UNSIGNED_BYTE, nullptr);
    glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
    glTexParameteri(GL_TEXTURE_2D_ARRAY, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameterf(GL_TEXTURE_2D_ARRAY, anisotropyLimit, anisotropy);
    glActiveTexture(GL_TEXTURE0);
}

void Materials::bake(int side) {
    if (side == size) return;
    size = side;
    allocate(color);
    allocate(relief);
    rlDrawRenderBatchActive();
    rlEnableFramebuffer(framebuffer);
    constexpr std::array<GLenum, 2> targets{GL_COLOR_ATTACHMENT0, GL_COLOR_ATTACHMENT1};
    glDrawBuffers(2, targets.data());
    rlViewport(0, 0, size, size);
    rlDisableColorBlend();
    glUseProgram(program.shader().id);
    glUniform1f(width, static_cast<float>(size));
    glBindVertexArray(triangle);
    for (int i = 0; i < layers; ++i) {
        for (const auto map : {color, relief})
            glFramebufferTextureLayer(GL_FRAMEBUFFER, targets[map], maps[map], 0, i);
        glUniform1i(layer, i);
        glDrawArrays(GL_TRIANGLES, 0, 3);
    }
    glBindVertexArray(0);
    glUseProgram(0);
    rlEnableColorBlend();
    EndTextureMode();
    for (const int unit : units) {
        glActiveTexture(GL_TEXTURE0 + unit);
        glGenerateMipmap(GL_TEXTURE_2D_ARRAY);
    }
    glActiveTexture(GL_TEXTURE0);
}
} // namespace rpc
