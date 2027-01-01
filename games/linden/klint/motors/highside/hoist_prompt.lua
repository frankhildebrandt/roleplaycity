local Hoists = require("games.linden.klint.motors.highside.hoists")
local Panel = require("games.linden.ui.panel")

-- Name the next movement of the lift within reach.
return function(view,fonts)
    local p = view.me and view.world and Hoists.near(view.me)
    if not p then return end
    local text = "E   ·   Hebebühne "..(view.world.open[p.id] and "anheben" or "absenken")
    local w,h = window.size()
    local width = math.min(w-24,fonts.bold:width(text,15,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xe026323a)
    Panel.label(fonts.bold,text,w/2,h-49,15,0xffb48c,width-16,"center")
end
