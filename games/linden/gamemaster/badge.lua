-- Remind a hidden game master, who sees the own figure as usual, that nobody else does.
local label = require("games.linden.ui.panel").label

return function(view, fonts)
    local direction, hidden = view.inbox and view.inbox.direction, false
    for _, entry in ipairs(direction and direction.running or {}) do hidden = hidden or entry.key == "hide" end
    if not hidden then return end
    local text, x = "Unsichtbar · Niemand sieht oder hört dich", window.size() / 2
    local width = math.min(x * 2 - 24, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect(x - width / 2, 12, width, 32, 10, 0xee11232a)
    label(fonts.bold, text, x, 28, 15, 0xffc399, width - 20, "center")
end
