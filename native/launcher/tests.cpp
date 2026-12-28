#include "view.hpp"

#include <cmath>
#include <iostream>

namespace {
bool matches(std::string_view input, launcher::Phase phase, std::string_view action, float progress) {
    launcher::Status status;
    if (!status.read(input) || status.phase != phase || std::abs(status.progress - progress) > 0.0001f)
        return false;
    return status.action() ? status.action() == action : action.empty();
}
} // namespace

int main() {
    using launcher::Phase;
    launcher::Panel panel;
    if (!panel.state.read("ready\t100\tBereit")) return 1;
    for (const float scale : {0.5f, 1.f, 1.5f, 2.f}) {
        panel.point(700 * scale, 535 * scale, launcher::width * scale, launcher::height * scale);
        if (!panel.hover) return 1;
        panel.point(647 * scale, 535 * scale, launcher::width * scale, launcher::height * scale);
        if (panel.hover) return 1;
    }
    if (!panel.state.read("download\t80\tLaden")) return 1;
    panel.point(700, 535, launcher::width, launcher::height);
    if (panel.hover || !panel.activate() || panel.state.phase != Phase::download) return 1;

    if (!matches("login\t0\tDiscord", Phase::login, "login", 0) ||
        !matches("auth\t0\tWarten", Phase::auth, "", 0) ||
        !matches("download\t62.25\tLaden", Phase::download, "", 0.6225f) ||
        !matches("ready\t100\tLos", Phase::ready, "play", 1) ||
        !matches("playing\t100\tSpiel läuft", Phase::playing, "", 1) ||
        !matches("error\t0\tFehler", Phase::error, "retry", 0) || !matches("exit\t0\t", Phase::exit, "", 0)) {
        std::cerr << "Unexpected launcher phase or action\n";
        return 1;
    }

    launcher::Status status;
    if (!status.read("auth\t0\tÖffne den Browser …\r") || status.message != "Öffne den Browser …") return 1;
    for (const auto* invalid : {"play", "unknown\t0\t", "ready\t\t", "ready\t10.\t\t", "ready\t-1\t",
                                "ready\t1.1.1\t", "ready\t100.1\t", "ready\tnan\t", "ready\t0\t\n"}) {
        if (status.read(invalid) || status.phase != Phase::auth || status.action()) {
            std::cerr << "Invalid launcher message accepted\n";
            return 1;
        }
    }
}
