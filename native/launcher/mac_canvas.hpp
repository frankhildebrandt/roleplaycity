#pragma once

#include "view.hpp"
#import <AppKit/AppKit.h>

namespace launcher {
class MacCanvas final : public Painter {
  public:
    MacCanvas();
    bool loaded() const;
    void setIcon() const;
    bool save(const Status& state, const std::filesystem::path& path);

  private:
    NSImage* photo;
    NSImage* badge;
    void picture(bool icon, Box box) override;
    void fade(Box box, bool horizontal, float from, float to) override;
    void fill(Box box, Color color, float radius) override;
    void text(std::string_view value, Box box, Font face, float size, Color color, bool center) override;
    void ring(float x, float y, float radius, float angle, float sweep, Color color) override;
    void triangle(float x, float y, bool down, Color color) override;
};
} // namespace launcher
