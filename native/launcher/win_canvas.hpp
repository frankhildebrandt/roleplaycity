#pragma once

#include "view.hpp"
#include <windows.h>
#include <objidl.h>
#include <gdiplus.h>

namespace launcher {
struct Artwork {
    Gdiplus::Bitmap photo{std::filesystem::path(backdrop).c_str()};
    Gdiplus::Bitmap badge{std::filesystem::path(logo).c_str()};

    bool loaded();
    bool save(const Status& state, const std::filesystem::path& file);
    void present(HDC target, int w, int h, const Panel& panel);
};
} // namespace launcher
