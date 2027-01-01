local UI = require("games.linden.ui.panel")

-- Draw the button that turns a list by one page, to the left with -1 and to the right with 1.
return function(r, direction, enabled)
    overlay.rect(r.x, r.y, r.w, r.h, 7, enabled and UI.hit(r, input.position()) and 0x365057 or 0x243b42)
    for _, dy in ipairs({-5, 5}) do
        overlay.line(r.cx - direction * 3, r.cy + dy, r.cx + direction * 2, r.cy, 2, enabled and 0x8ce3c2 or 0x647880)
    end
end
