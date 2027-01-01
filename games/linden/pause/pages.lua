-- The choices of the menu and where they lie in the window.
local Panel = require("games.linden.ui.panel")
local Pages = {
    menu = {title = "Pause", back = "resume", {"resume", "Weiterspielen"}, {"settings", "Einstellungen"}, {"map", "Karte"},
            {"leave", "Spiel beenden"}, {"discord", "Discord", link = true}, {"issues", "GitHub Issues", link = true}},
    quit = {title = "Spiel beenden?", back = "stay", {"stay", "Weiterspielen"}, {"quit", "Spiel beenden"}},
}

-- "top" is the middle of the first line of the status, "line" the height of each one.
function Pages.layout(page, lines)
    local l = Panel.layout(1, 1)
    local small, pad = l.small, l.pad
    l.line, l.top = small and 21 or 30, small and 66 or 128
    l.button, l.gap = small and 34 or 50, small and 5 or 10
    l.hint = l.h - pad - (small and 2 or 4)
    local y, links = l.top + lines * l.line + (small and 2 or 14), 0
    l.areas = {}
    for i, entry in ipairs(Pages[page]) do
        if entry.link then
            local width = (l.size - l.gap) / 2
            l.areas[i] = Panel.rect(l.x + links * (width + l.gap), y + (small and 4 or 14), width, small and 28 or 40)
            links = links + 1
        else
            l.areas[i] = Panel.rect(l.x, y, l.size, l.button)
            y = y + l.button + l.gap
        end
    end
    l.note = y + (links > 0 and (small and 47 or 80) or (small and 14 or 24))
    return l
end

return Pages
