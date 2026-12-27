#pragma once

#include <raylib.h>

namespace launcher {
struct Status;

class View {
  public:
    static constexpr int width = 960;
    static constexpr int height = 600;
    static constexpr auto backdrop = "assets/launcher/lindenkai.jpg";
    static constexpr auto icon = "assets/roleplaycity.png";
    static constexpr Rectangle button{648, 504, 268, 56};
    View();
    View(const View&) = delete;
    View& operator=(const View&) = delete;
    ~View();

    bool loaded() const;
    void draw(const Status& state, bool hover) const;

  private:
    void scene() const;
    void footer(const Status& state, bool hover) const;
    Texture2D photo, logo;
    Font body, bold, title;
};
} // namespace launcher
