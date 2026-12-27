#pragma once

#include <raylib.h>

#include <cstdint>
#include <vector>

namespace rpc {
class Geometry {
  public:
    Geometry() = default;
    Geometry(const Geometry&) = delete;
    Geometry& operator=(const Geometry&) = delete;
    ~Geometry();

    void box(Vector3 center, Vector3 size, uint32_t color, Vector3 rotation);
    void tube(Vector3 from, Vector3 to, float base, float tip, int sides, uint32_t color);
    void oval(Vector3 center, Vector3 radius, int sides, uint32_t color);
    void triangle(Vector3 a, Vector3 b, Vector3 c, uint32_t color);
    void upload();
    void release();
    const Mesh& mesh() const { return gpu; }

  private:
    void quad(Vector3 a, Vector3 b, Vector3 c, Vector3 d, uint32_t color);
    Mesh gpu{};
    std::vector<Vector3> vertices;
    std::vector<Vector3> normals;
    std::vector<Color> colors;
};
} // namespace rpc
