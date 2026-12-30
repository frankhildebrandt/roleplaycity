local Weapons = require("games.linden.combat.weapons")
local light, shade = 0xfff9ee, 0x90101a20

-- Four short strokes around the centre of the picture, readable on snow and at night.
return function(me)
    local state = me and me.state
    local weapon = state and state.aim and Weapons[state.weapon]
    if not weapon or not weapon.range then return end
    local w, h = window.size()
    local x, y, near, far = w / 2, h / 2, 6, 13
    for _, stroke in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) do
        local u, v = unpack(stroke)
        overlay.line(x + u*near, y + v*near, x + u*far, y + v*far, 4, shade)
        overlay.line(x + u*near, y + v*near, x + u*far, y + v*far, 2, light)
    end
end
