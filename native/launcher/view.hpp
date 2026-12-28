#pragma once

#include "status.hpp"

#include <cstdint>
#include <filesystem>
#include <functional>
#include <string_view>

namespace launcher {
inline constexpr int width = 960;
inline constexpr int height = 600;
inline constexpr auto backdrop = "assets/launcher/lindenkai.jpg";
inline constexpr auto logo = "assets/roleplaycity.png";

struct Box {
    float x, y, w, h;
};

using Color = std::uint32_t;
enum class Font { body, bold, title };

// Coordinates stay in the same logical space for drawing, hit testing and offline previews.
struct Painter {
    virtual void picture(bool icon, Box box) = 0;
    virtual void fade(Box box, bool horizontal, float from, float to) = 0;
    virtual void fill(Box box, Color color, float radius = 0) = 0;
    virtual void text(std::string_view value, Box box, Font face, float size, Color color,
                      bool center = false) = 0;
    virtual void ring(float x, float y, float radius, float angle, float sweep, Color color) = 0;
    virtual void triangle(float x, float y, bool down, Color color) = 0;

  protected:
    ~Painter() = default;
};

void draw(Painter& painter, const Status& state, bool hover = false, float angle = 0);

struct Panel {
    Channel input;
    Status state;
    bool hover{}, dirty = true;

    bool poll();
    void point(float x, float y, float w, float h);
    bool activate();
};

// Native backends render the same layout into a window or an offscreen bitmap.
int run(const std::filesystem::path& preview, bool check);
using SaveFrame = std::function<bool(const Status&, const std::filesystem::path&)>;
bool previewFrames(const std::filesystem::path& prefix, const SaveFrame& save);
} // namespace launcher
