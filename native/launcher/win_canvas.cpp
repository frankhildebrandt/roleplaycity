#include "win_canvas.hpp"

#include <string>

namespace launcher {
namespace {
using namespace Gdiplus;

Gdiplus::Color ink(Color rgb, float alpha = 1) {
    return Gdiplus::Color(static_cast<BYTE>(alpha * 255), static_cast<BYTE>(rgb >> 16),
                          static_cast<BYTE>(rgb >> 8), static_cast<BYTE>(rgb));
}

std::wstring wide(std::string_view value) {
    const auto length = static_cast<int>(value.size());
    std::wstring result(length, L'\0');
    result.resize(MultiByteToWideChar(CP_UTF8, 0, value.data(), length, result.data(), length));
    return result;
}

class Canvas final : public Painter {
  public:
    Canvas(Artwork& art, Bitmap& bitmap) : images(art), g(&bitmap) {
        g.SetPageUnit(UnitPixel);
        g.ScaleTransform(float(bitmap.GetWidth()) / width, float(bitmap.GetHeight()) / height);
        g.SetSmoothingMode(SmoothingModeAntiAlias);
        g.SetInterpolationMode(InterpolationModeHighQualityBicubic);
        g.SetTextRenderingHint(TextRenderingHintAntiAliasGridFit);
    }

  private:
    Artwork& images;
    Graphics g;

    void picture(bool icon, Box b) override {
        g.DrawImage(icon ? &images.badge : &images.photo, RectF(b.x, b.y, b.w, b.h));
    }

    void fade(Box b, bool horizontal, float from, float to) override {
        const RectF rect(b.x, b.y, b.w, b.h);
        LinearGradientBrush brush(rect, ink(0x081823, from), ink(0x081823, to),
                                  horizontal ? LinearGradientModeHorizontal : LinearGradientModeVertical);
        g.FillRectangle(&brush, rect);
    }

    void fill(Box b, Color color, float r) override {
        SolidBrush brush(ink(color));
        if (!r) {
            g.FillRectangle(&brush, RectF(b.x, b.y, b.w, b.h));
            return;
        }
        const float d = r * 2;
        GraphicsPath path;
        path.AddArc(b.x, b.y, d, d, 180.f, 90.f);
        path.AddArc(b.x + b.w - d, b.y, d, d, 270.f, 90.f);
        path.AddArc(b.x + b.w - d, b.y + b.h - d, d, d, 0.f, 90.f);
        path.AddArc(b.x, b.y + b.h - d, d, d, 90.f, 90.f);
        path.CloseFigure();
        g.FillPath(&brush, &path);
    }

    void text(std::string_view value, Box b, Font face, float size, Color color, bool center) override {
        const auto label = wide(value);
        const auto style = face == Font::body ? FontStyleRegular : FontStyleBold;
        const bool title = face == Font::title;
        FontFamily preferred(title ? L"Georgia" : L"Segoe UI");
        const FontFamily* family = &preferred;
        if (preferred.GetLastStatus() != Gdiplus::Ok || !preferred.IsStyleAvailable(style))
            family = title ? FontFamily::GenericSerif() : FontFamily::GenericSansSerif();
        Gdiplus::Font font(family, size, style, UnitPixel);
        StringFormat format(StringFormat::GenericTypographic());
        format.SetFormatFlags(StringFormatFlagsLineLimit);
        format.SetTrimming(StringTrimmingEllipsisWord);
        if (center) format.SetAlignment(StringAlignmentCenter);
        SolidBrush brush(ink(color));
        g.DrawString(label.c_str(), static_cast<int>(label.size()), &font, RectF(b.x, b.y, b.w, b.h), &format,
                     &brush);
    }

    void ring(float x, float y, float r, float angle, float sweep, Color color) override {
        Pen pen(ink(color), 2);
        g.DrawArc(&pen, RectF(x - r, y - r, 2 * r, 2 * r), angle, sweep);
    }

    void triangle(float x, float y, bool down, Color color) override {
        const PointF play[] = {{x - 13, y - 8}, {x - 13, y + 8}, {x, y}};
        const PointF pin[] = {{x - 6, y}, {x + 6, y}, {x, y + 8}};
        SolidBrush brush(ink(color));
        g.FillPolygon(&brush, down ? pin : play, 3);
    }
};
} // namespace

bool Artwork::loaded() {
    return photo.GetLastStatus() == Gdiplus::Ok && badge.GetLastStatus() == Gdiplus::Ok && photo.GetWidth() &&
           badge.GetWidth();
}

// Finish rendering into the bitmap before GDI+ saves or presents it.
bool Artwork::save(const Status& state, const std::filesystem::path& file) {
    constexpr CLSID png{0x557cf406, 0x1a04, 0x11d3, {0x9a, 0x73, 0x00, 0x00, 0xf8, 0x1e, 0xf3, 0x2e}};
    Gdiplus::Bitmap bitmap(width, height, PixelFormat32bppPARGB);
    {
        Canvas painter(*this, bitmap);
        draw(painter, state);
    }
    return bitmap.Save(file.c_str(), &png, nullptr) == Gdiplus::Ok;
}

void Artwork::present(HDC target, int w, int h, const Panel& panel) {
    if (w <= 0 || h <= 0) return;
    Gdiplus::Bitmap bitmap(w, h, PixelFormat32bppPARGB);
    {
        Canvas painter(*this, bitmap);
        draw(painter, panel.state, panel.hover, static_cast<float>(GetTickCount64() % 1200) * 0.3f);
    }
    Gdiplus::Graphics out(target);
    out.DrawImage(&bitmap, 0, 0, w, h);
}
} // namespace launcher
