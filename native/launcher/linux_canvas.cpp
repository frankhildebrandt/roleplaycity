#include "linux_canvas.hpp"

#include <algorithm>
#include <cmath>

namespace launcher {
namespace {
constexpr double radians = G_PI / 180;

void ink(cairo_t* cr, Color rgb) {
    cairo_set_source_rgb(cr, (rgb >> 16 & 255) / 255.0, (rgb >> 8 & 255) / 255.0, (rgb & 255) / 255.0);
}

class Canvas final : public Painter {
  public:
    Canvas(Artwork& art, cairo_t* context, double pixels) : images(art), cr(context), density(pixels) {}

  private:
    Artwork& images;
    cairo_t* cr;
    double density;

    void picture(bool icon, Box b) override { (icon ? images.badge : images.photo).draw(cr, b, density); }

    void fade(Box b, bool horizontal, float from, float to) override {
        auto* shade = cairo_pattern_create_linear(b.x, b.y, horizontal ? b.x + b.w : b.x,
                                                  horizontal ? b.y : b.y + b.h);
        cairo_pattern_add_color_stop_rgba(shade, 0, 8 / 255.0, 24 / 255.0, 35 / 255.0, from);
        cairo_pattern_add_color_stop_rgba(shade, 1, 8 / 255.0, 24 / 255.0, 35 / 255.0, to);
        cairo_set_source(cr, shade);
        cairo_pattern_destroy(shade);
        cairo_rectangle(cr, b.x, b.y, b.w, b.h);
        cairo_fill(cr);
    }

    void fill(Box b, Color color, float r) override {
        ink(cr, color);
        cairo_new_path(cr);
        if (r) {
            cairo_arc(cr, b.x + r, b.y + r, r, 180 * radians, 270 * radians);
            cairo_arc(cr, b.x + b.w - r, b.y + r, r, 270 * radians, 360 * radians);
            cairo_arc(cr, b.x + b.w - r, b.y + b.h - r, r, 0, 90 * radians);
            cairo_arc(cr, b.x + r, b.y + b.h - r, r, 90 * radians, 180 * radians);
            cairo_close_path(cr);
        } else {
            cairo_rectangle(cr, b.x, b.y, b.w, b.h);
        }
        cairo_fill(cr);
    }

    void text(std::string_view value, Box b, Font face, float size, Color color, bool center) override {
        auto* layout = pango_cairo_create_layout(cr);
        auto* font = pango_font_description_from_string(
            face == Font::title ? "Georgia,Gelasio,Liberation Serif,Noto Serif,DejaVu Serif,serif"
                                : "Segoe UI,Inter,Noto Sans,Liberation Sans,DejaVu Sans,sans-serif");
        if (face != Font::body) pango_font_description_set_weight(font, PANGO_WEIGHT_BOLD);
        pango_font_description_set_absolute_size(font, size * PANGO_SCALE);
        pango_layout_set_font_description(layout, font);
        pango_layout_set_text(layout, value.data(), static_cast<int>(value.size()));
        if (center) {
            // Installed fonts differ in width. Keep button labels clear of the arrow beside them.
            int natural;
            pango_layout_get_size(layout, &natural, nullptr);
            const double room = b.w * 0.76 * PANGO_SCALE;
            if (natural > room) {
                pango_font_description_set_absolute_size(font, size * PANGO_SCALE * room / natural);
                pango_layout_set_font_description(layout, font);
            }
        }
        pango_font_description_free(font);
        pango_layout_set_width(layout, static_cast<int>(b.w * PANGO_SCALE));
        pango_layout_set_height(layout, static_cast<int>(b.h * PANGO_SCALE));
        pango_layout_set_ellipsize(layout, PANGO_ELLIPSIZE_END);
        if (center) pango_layout_set_alignment(layout, PANGO_ALIGN_CENTER);
        ink(cr, color);
        cairo_move_to(cr, b.x, b.y);
        pango_cairo_show_layout(cr, layout);
        g_object_unref(layout);
    }

    void ring(float x, float y, float r, float angle, float sweep, Color color) override {
        ink(cr, color);
        cairo_set_line_width(cr, 2);
        cairo_new_path(cr);
        cairo_arc(cr, x, y, r, angle * radians, (angle + sweep) * radians);
        cairo_stroke(cr);
    }

    void triangle(float x, float y, bool down, Color color) override {
        ink(cr, color);
        cairo_new_path(cr);
        cairo_move_to(cr, down ? x - 6 : x - 13, down ? y : y - 8);
        cairo_line_to(cr, down ? x + 6 : x - 13, down ? y : y + 8);
        cairo_line_to(cr, x, down ? y + 8 : y);
        cairo_close_path(cr);
        cairo_fill(cr);
    }
};
} // namespace

void Picture::draw(cairo_t* cr, Box b, double density) {
    const int w = std::max(1, int(std::lround(b.w * density)));
    const int h = std::max(1, int(std::lround(b.h * density)));
    if (!scaled || cairo_image_surface_get_width(scaled.get()) != w ||
        cairo_image_surface_get_height(scaled.get()) != h) {
        const Image fitted(gdk_pixbuf_scale_simple(source.get(), w, h, GDK_INTERP_BILINEAR));
        if (!fitted) return;
        scaled.reset(cairo_image_surface_create(CAIRO_FORMAT_ARGB32, w, h));
        auto* copy = cairo_create(scaled.get());
        gdk_cairo_set_source_pixbuf(copy, fitted.get(), 0, 0);
        cairo_paint(copy);
        cairo_destroy(copy);
    }
    cairo_save(cr);
    cairo_translate(cr, b.x, b.y);
    cairo_scale(cr, double(b.w) / w, double(b.h) / h);
    cairo_set_source_surface(cr, scaled.get(), 0, 0);
    cairo_paint(cr);
    cairo_restore(cr);
}

bool Artwork::save(const Status& state, const std::filesystem::path& file) {
    const Surface surface(cairo_image_surface_create(CAIRO_FORMAT_ARGB32, width, height));
    auto* cr = cairo_create(surface.get());
    Canvas painter(*this, cr, 1);
    draw(painter, state);
    const bool drawn = cairo_status(cr) == CAIRO_STATUS_SUCCESS;
    cairo_destroy(cr);
    return drawn && cairo_surface_write_to_png(surface.get(), file.c_str()) == CAIRO_STATUS_SUCCESS;
}

void Artwork::present(cairo_t* cr, int w, int h, int density, const Panel& panel) {
    if (w <= 0 || h <= 0) return;
    cairo_scale(cr, double(w) / width, double(h) / height);
    Canvas painter(*this, cr, double(w) / width * density);
    draw(painter, panel.state, panel.hover, float(g_get_monotonic_time() / 1000 % 1200) * 0.3f);
}
} // namespace launcher
