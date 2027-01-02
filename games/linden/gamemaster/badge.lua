-- Remind a hidden game master, who sees the own figure as usual, that nobody else does.
local label = require("games.linden.ui.panel").label
local Direction = require("games.linden.gamemaster.inbox")

return function(view, fonts)
    if not (view.inbox and Direction.hidden(view.inbox)) then return end
    local text, x = "Unsichtbar · Niemand sieht oder hört dich", window.size() / 2
    local width = math.min(x * 2 - 24, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect(x - width / 2, 12, width, 32, 10, 0xee11232a)
    label(fonts.bold, text, x, 28, 15, 0xffc399, width - 20, "center")
end
