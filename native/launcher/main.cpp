#include "view.hpp"

#include <array>
#include <csignal>
#include <filesystem>

namespace fs = std::filesystem;

namespace launcher {
bool previewFrames(const fs::path& prefix, const SaveFrame& save) {
    constexpr std::array samples{
        "login\t0\tDu brauchst eine Mitgliedschaft auf dem Discord-Server von RoleplayCity.",
        "auth\t0\tBestätige die Anmeldung im Browser und kehre dann hierher zurück.",
        "download\t63.2\tSpieldaten werden geladen · 86,2 MB von 136,4 MB",
        "ready\t100\tDie Spieldaten sind aktuell. Viel Spaß auf der Insel!",
        "playing\t100\tDas Fenster schließt sich und erscheint nach dem Spiel wieder.",
        "error\t0\tDie Verbindung zum Server wurde unterbrochen. Versuche es in einem Moment erneut.",
    };
    for (const std::string_view line : samples) {
        Status state;
        auto file = prefix;
        file += "-" + std::string(line.substr(0, line.find('\t'))) + ".png";
        if (!state.read(line) || !save(state, file)) return false;
    }
    return true;
}
} // namespace launcher

#ifdef _WIN32
int wmain(int argc, wchar_t** argv) {
#else
int main(int argc, char** argv) {
    std::signal(SIGPIPE, SIG_IGN);
#endif
    const bool check = argc == 2 && fs::path(argv[1]) == "--check";
    const bool preview = argc == 3 && fs::path(argv[1]) == "--preview";
    if (argc != 1 && !check && !preview) return 2;
    const auto prefix = preview ? fs::absolute(argv[2]) : fs::path{};
    if (!fs::is_regular_file(launcher::backdrop)) {
        auto folder = fs::absolute(argv[0]).parent_path();
#ifdef __APPLE__
        if (folder.filename() == "MacOS") folder = folder.parent_path() / "Resources";
#endif
        fs::current_path(folder);
    }
    return launcher::run(prefix, check);
}
