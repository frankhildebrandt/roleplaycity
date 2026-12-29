local reception = require("games.linden.klint.kcpd.lobby.reception")
local public = require("games.linden.klint.kcpd.lobby.public")
local custody = require("games.linden.klint.kcpd.lobby.custody")
local yard = require("games.linden.klint.kcpd.lobby.yard")

return function(b)
    reception(b)
    public(b)
    custody(b)
    local floor = b.y
    b.y = 0.15
    yard(b)
    b.y = floor
end
