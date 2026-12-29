#pragma once

#include "canvas.hpp"

#include <array>
#include <memory>
#include <optional>
#include <string>
#include <vector>

namespace rpc::gpu {
class Painter;

class Typeface {
  public:
    Typeface(const std::string& path, std::shared_ptr<Painter> painter);
    Typeface(const Typeface&) = delete;
    Typeface& operator=(const Typeface&) = delete;
    ~Typeface();

    float width(const std::string& text, float size, float spacing) const;
    void draw(const std::string& text, float x, float y, float size, uint32_t rgb, float spacing);
    void sign(const std::string& text, float x, float y, float z, float size, float yaw, uint32_t rgb,
              float tracking, std::optional<float> glow);

  private:
    void layout(const std::string& text, Vector2 start, float size, Color tint, float spacing);
    void glyph(int index, Vector2 position, float scale, Color tint);

    std::shared_ptr<Painter> painter;
    std::array<GlyphInfo, 224> glyphs{};
    std::array<Rectangle, 224> rectangles{};
    Font font{};
    std::vector<Ink> vertices;
};
} // namespace rpc::gpu
