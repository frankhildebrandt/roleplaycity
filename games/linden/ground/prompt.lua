local Gamepad = require("games.linden.gamepad")
local Goods = require("games.linden.economy.goods")
local Panel = require("games.linden.ui.panel")
local Service = require("games.linden.service")
local front = require("games.linden.ground.front")

-- Name the bag in front with its two keys. E may belong to a door, a seat or a till instead. Without a free hand F
-- belongs to a car within reach, which has its own prompt.
return function(view, fonts)
    local p, inbox = view.me, view.inbox
    if not view.canShop or not window.focused() or inbox.paused or inbox.warning then return end
    local item, room = front(view.world, p, inbox)
    local fleet = view.world and view.world.vehicles
    if not item or not room and fleet and fleet:nearest(p) then return end
    local open, lift = "E", "F"
    if Gamepad.used() then open, lift = "X", "B" end
    local _, key = Service.at(view.world, p, {managed = true, players = view.players, inbox = inbox})
    local text = Goods[item.spot.id].name .. "   ·   " .. (key and open .. " Öffnen   ·   " or "") .. (room and lift .. " Aufheben" or "Hände voll")
    local w, h = window.size()
    local width = math.min(w - 24, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect((w - width)/2, h - 112, width, 38, 10, 0xee142127)
    Panel.label(fonts.bold, text, w/2, h - 93, 15, 0xffc16a, width - 16, "center")
    return true
end
