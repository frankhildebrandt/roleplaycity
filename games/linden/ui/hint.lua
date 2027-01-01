-- The dark strip above the lower edge that says what a key does right here.
local Panel = require("games.linden.ui.panel")

return function(font, text, lift)
    local w, h = window.size()
    local width = math.min(w - 24, font:width(text, 15, 0) + 36)
    overlay.rect((w - width)/2, h - lift, width, 38, 10, 0xee142127)
    Panel.label(font, text, w/2, h - lift + 19, 15, 0xffc16a, width - 16, "center")
end
