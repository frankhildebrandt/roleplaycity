#include "linux_canvas.hpp"

#include <algorithm>

namespace launcher {
namespace {
struct Window {
    Artwork& images;
    GtkWidget* frame{};
    GtkWidget* view{};
    Panel panel{};
    bool held{};

    void refresh() {
        if (!panel.dirty) return;
        gtk_widget_queue_draw(view);
        panel.dirty = false;
    }

    void point(double x, double y) {
        panel.point(float(x), float(y), float(gtk_widget_get_allocated_width(view)),
                    float(gtk_widget_get_allocated_height(view)));
        auto* surface = gtk_widget_get_window(view);
        auto* cursor =
            panel.hover ? gdk_cursor_new_from_name(gtk_widget_get_display(view), "pointer") : nullptr;
        gdk_window_set_cursor(surface, cursor);
        if (cursor) g_object_unref(cursor);
        refresh();
    }

    void activate() {
        if (panel.activate())
            refresh();
        else
            gtk_widget_destroy(frame);
    }
};

Window& self(gpointer data) {
    return *static_cast<Window*>(data);
}

gboolean paint(GtkWidget* view, cairo_t* cr, gpointer data) {
    auto& app = self(data);
    app.images.present(cr, gtk_widget_get_allocated_width(view), gtk_widget_get_allocated_height(view),
                       gtk_widget_get_scale_factor(view), app.panel);
    return TRUE;
}

gboolean move(GtkWidget*, GdkEventMotion* event, gpointer data) {
    self(data).point(event->x, event->y);
    return TRUE;
}

gboolean leave(GtkWidget*, GdkEventCrossing*, gpointer data) {
    self(data).point(-1, -1);
    return TRUE;
}

gboolean press(GtkWidget*, GdkEventButton* event, gpointer data) {
    auto& app = self(data);
    if (event->type != GDK_BUTTON_PRESS || event->button != GDK_BUTTON_PRIMARY) return TRUE;
    app.point(event->x, event->y);
    if (app.panel.hover) app.activate();
    return TRUE;
}

// GDK repeats key presses while a key is held.
gboolean key(GtkWidget*, GdkEventKey* event, gpointer data) {
    auto& app = self(data);
    switch (event->keyval) {
    case GDK_KEY_Return:
    case GDK_KEY_KP_Enter:
    case GDK_KEY_space:
        break;
    default:
        return FALSE;
    }
    const bool pressed = event->type == GDK_KEY_PRESS;
    const bool first = pressed && !app.held;
    app.held = pressed;
    if (first) app.activate();
    return TRUE;
}

gboolean poll(gpointer data) {
    auto& app = self(data);
    if (app.panel.poll())
        app.refresh();
    else
        gtk_widget_destroy(app.frame);
    return G_SOURCE_CONTINUE;
}

// Leave room for panels and decorations on small screens.
double fit(GtkWidget* frame) {
    auto* display = gtk_widget_get_display(frame);
    auto* monitor = gdk_display_get_primary_monitor(display);
    if (!monitor) monitor = gdk_display_get_monitor(display, 0);
    if (!monitor) return 1;
    GdkRectangle area;
    gdk_monitor_get_workarea(monitor, &area);
    const double scale = std::min((area.width - 32) / double(width), (area.height - 100) / double(height));
    return scale > 0 ? std::min(1.0, scale) : 1;
}

int window(Artwork& art) {
    // The desktop matches this name with the application's icon and launcher entry.
    g_set_prgname("roleplaycity");
    if (!gtk_init_check(nullptr, nullptr)) return 1;
    Window app{art};
    app.frame = gtk_window_new(GTK_WINDOW_TOPLEVEL);
    app.view = gtk_drawing_area_new();
    auto* frame = GTK_WINDOW(app.frame);
    gtk_window_set_title(frame, "RoleplayCity");
    gtk_window_set_icon_from_file(frame, logo, nullptr);
    gtk_window_set_position(frame, GTK_WIN_POS_CENTER);
    gtk_window_set_resizable(frame, FALSE);
    const double scale = fit(app.frame);
    gtk_widget_set_size_request(app.view, int(width * scale), int(height * scale));
    gtk_widget_add_events(app.view, GDK_POINTER_MOTION_MASK | GDK_LEAVE_NOTIFY_MASK | GDK_BUTTON_PRESS_MASK);
    gtk_container_add(GTK_CONTAINER(app.frame), app.view);
    g_signal_connect(app.view, "draw", G_CALLBACK(paint), &app);
    g_signal_connect(app.view, "motion-notify-event", G_CALLBACK(move), &app);
    g_signal_connect(app.view, "leave-notify-event", G_CALLBACK(leave), &app);
    g_signal_connect(app.view, "button-press-event", G_CALLBACK(press), &app);
    g_signal_connect(app.frame, "key-press-event", G_CALLBACK(key), &app);
    g_signal_connect(app.frame, "key-release-event", G_CALLBACK(key), &app);
    g_signal_connect(app.frame, "destroy", G_CALLBACK(gtk_main_quit), nullptr);
    gtk_widget_show_all(app.frame);
    const auto timer = g_timeout_add(33, poll, &app);
    gtk_main();
    g_source_remove(timer);
    return 0;
}
} // namespace

int run(const std::filesystem::path& preview, bool check) {
    Artwork art;
    if (!art.loaded()) return 2;
    if (check) return 0;
    if (preview.empty()) return window(art);
    return previewFrames(preview, [&](const Status& state, const auto& file) { return art.save(state, file); })
               ? 0
               : 1;
}
} // namespace launcher
