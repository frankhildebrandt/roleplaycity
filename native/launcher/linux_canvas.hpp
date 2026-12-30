#pragma once

#include "view.hpp"

#include <gtk/gtk.h>

#include <memory>

namespace launcher {
struct Release {
    void operator()(GdkPixbuf* image) const { g_object_unref(image); }
    void operator()(cairo_surface_t* surface) const { cairo_surface_destroy(surface); }
};
using Image = std::unique_ptr<GdkPixbuf, Release>;
using Surface = std::unique_ptr<cairo_surface_t, Release>;

// Keep the artwork at the current pixel size instead of resampling the photo for every frame.
class Picture {
  public:
    explicit Picture(const char* file) : source(gdk_pixbuf_new_from_file(file, nullptr)) {}
    bool loaded() const { return source != nullptr; }
    void draw(cairo_t* cr, Box box, double density);

  private:
    Image source;
    Surface scaled;
};

struct Artwork {
    Picture photo{backdrop};
    Picture badge{logo};

    bool loaded() const { return photo.loaded() && badge.loaded(); }
    bool save(const Status& state, const std::filesystem::path& file);
    void present(cairo_t* cr, int w, int h, int density, const Panel& panel);
};
} // namespace launcher
