#pragma once

#include "frame.hpp"

#include <raylib.h>
#include <rlgl.h>

#include <stdexcept>
#include <string>
#include <utility>

namespace rpc {
// Raylib samples albedo at zero. Imported objects use the next two units and clothes use slot six.
// The nine shared scene maps occupy the remaining units guaranteed by OpenGL 3.3.
enum TextureUnit {
    objectNormalUnit = 1,
    objectFinishUnit,
    fabricUnit = 6,
    materialUnit,
    reliefUnit,
    reflectionUnit,
    shadowUnit,
    shadowDepthUnit,
    noiseUnit,
    skylightUnit,
    lampCellUnit,
    lampShadowUnit
};

inline void bindTexture(int unit, unsigned int target, unsigned int texture) {
    glActiveTexture(GL_TEXTURE0 + unit);
    glBindTexture(target, texture);
    glActiveTexture(GL_TEXTURE0);
}

// A linked shader with the shared frame block and samplers attached.
class Program {
  public:
    Program(const std::string& vertex, const std::string& fragment)
        : program(LoadShaderFromMemory(vertex.c_str(), fragment.c_str())) {
        if (program.id == rlGetShaderIdDefault()) throw std::runtime_error("World shader failed to compile");
        attach("Frame", frameSlot);
        attach("Lamps", lampSlot);
        glUseProgram(program.id);
        for (const auto& [name, unit] : {std::pair{"reflectionMap", reflectionUnit},
                                         {"shadowMap", shadowUnit},
                                         {"shadowDepth", shadowDepthUnit},
                                         {"noiseMap", noiseUnit},
                                         {"fabricSheet", fabricUnit},
                                         {"materialMap", materialUnit},
                                         {"reliefMap", reliefUnit},
                                         {"normalMap", objectNormalUnit},
                                         {"finishMap", objectFinishUnit},
                                         {"skyVolume", skylightUnit},
                                         {"lampCells", lampCellUnit},
                                         {"lampShadow", lampShadowUnit}})
            glUniform1i(uniform(name), unit);
        glUseProgram(0);
    }
    Program(const Program&) = delete;
    Program& operator=(const Program&) = delete;
    ~Program() { UnloadShader(program); }

    const Shader& shader() const { return program; }
    int uniform(const char* name) const { return glGetUniformLocation(program.id, name); }

  private:
    void attach(const char* name, UniformSlot slot) const {
        const auto block = glGetUniformBlockIndex(program.id, name);
        if (block != GL_INVALID_INDEX) glUniformBlockBinding(program.id, block, slot);
    }

    Shader program;
};
} // namespace rpc
