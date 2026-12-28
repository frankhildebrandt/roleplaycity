#include "skylight.hpp"

#ifndef RPC_GPU
namespace {
constexpr int side = rpc::SkylightGrid::side, height = rpc::SkylightGrid::height;
constexpr int texels = rpc::SkylightGrid::texels;

unsigned int makeVolume() {
    unsigned int id = 0;
    glGenTextures(1, &id);
    glBindTexture(GL_TEXTURE_3D, id);
    glTexImage3D(GL_TEXTURE_3D, 0, GL_RG8, side, side, height, 0, GL_RG, GL_UNSIGNED_BYTE, nullptr);
    glTexParameteri(GL_TEXTURE_3D, GL_TEXTURE_MAX_LEVEL, 0);
    glTexParameteri(GL_TEXTURE_3D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_3D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    for (const auto axis : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T, GL_TEXTURE_WRAP_R})
        glTexParameteri(GL_TEXTURE_3D, axis, GL_CLAMP_TO_EDGE);
    glBindTexture(GL_TEXTURE_3D, 0);
    return id;
}
} // namespace

namespace rpc {
Skylight::Skylight(const std::string& vertex, const std::string& fragment)
    : program(vertex, fragment), slice(program.uniform("slice")) {
    unsigned int color = 0;
    glGenTextures(1, &color);
    glBindTexture(GL_TEXTURE_2D, color);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RG16F, texels, texels, 0, GL_RG, GL_FLOAT, nullptr);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAX_LEVEL, 0);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glBindTexture(GL_TEXTURE_2D, 0);
    cover.id = rlLoadFramebuffer();
    cover.texture = {color, texels, texels, 1, 0};
    cover.depth.id = rlLoadTextureDepth(texels, texels, true);
    rlFramebufferAttach(cover.id, color, RL_ATTACHMENT_COLOR_CHANNEL0, RL_ATTACHMENT_TEXTURE2D, 0);
    rlFramebufferAttach(cover.id, cover.depth.id, RL_ATTACHMENT_DEPTH, RL_ATTACHMENT_RENDERBUFFER, 0);
    if (!rlFramebufferComplete(cover.id)) throw std::runtime_error("Height map framebuffer not available");
    for (auto& volume : volumes)
        volume = makeVolume();
    glGenFramebuffers(1, &framebuffer);
    glGenVertexArrays(1, &triangle);
}

Skylight::~Skylight() {
    glDeleteVertexArrays(1, &triangle);
    glDeleteFramebuffers(1, &framebuffer);
    glDeleteTextures(2, volumes.data());
    rlUnloadTexture(cover.texture.id);
    rlUnloadFramebuffer(cover.id);
}

Matrix Skylight::begin(Vector3 focus) {
    BeginTextureMode(cover);
    glClearColor(-1000, 0, 0, 0);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    rlEnableDepthTest();
    rlDisableColorBlend();
    return grid.locate(focus);
}

void Skylight::finish() {
    rlDisableDepthTest();
    rlEnableColorBlend();
    EndTextureMode();
    grid.restart();
}

void Skylight::advance() {
    if (!grid.baking()) return;
    rlDrawRenderBatchActive();
    rlEnableFramebuffer(framebuffer);
    rlViewport(0, 0, side, side);
    rlDisableColorBlend();
    glUseProgram(program.shader().id);
    glBindTexture(GL_TEXTURE_2D, cover.texture.id);
    glBindVertexArray(triangle);
    grid.advance([&](int target, int next) {
        constexpr GLenum slots[]{GL_COLOR_ATTACHMENT0, GL_COLOR_ATTACHMENT1, GL_COLOR_ATTACHMENT2,
                                 GL_COLOR_ATTACHMENT3};
        static_assert(std::size(slots) == SkylightGrid::slicesPerFrame);
        for (int i = 0; i < SkylightGrid::slicesPerFrame; ++i)
            glFramebufferTextureLayer(GL_FRAMEBUFFER, slots[i], volumes[target], 0, next + i);
        glDrawBuffers(SkylightGrid::slicesPerFrame, slots);
        glUniform1f(slice, static_cast<float>(next));
        glDrawArrays(GL_TRIANGLES, 0, 3);
    });
    glBindVertexArray(0);
    glUseProgram(0);
    rlEnableColorBlend();
    EndTextureMode();
}

void Skylight::publish(Frame& frame) const {
    grid.publish(frame);
    bindTexture(skylightUnit, GL_TEXTURE_3D, volumes[grid.current()]);
}
} // namespace rpc
#endif
