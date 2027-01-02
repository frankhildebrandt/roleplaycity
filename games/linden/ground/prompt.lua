local Gamepad = require("games.linden.gamepad")
local Goods = require("games.linden.economy.goods")
local Panel = require("games.linden.ui.panel")
local Service = require("games.linden.service")
local Handle = require("games.linden.handle")
local front = require("games.linden.ground.front")

-- The keys the bag in front answers to. E may belong to a door, a seat or a till instead, and F to the own job.
local function keys(view, deed, room)
    local _, key = Service.at(view.world, view.me, {managed = true, players = view.players, inbox = view.inbox})
    local open, lift = "E", "F"
    if Gamepad.used() then open, lift = "X", "B" end
    local text = key and "   ·   " .. open .. " Öffnen" or ""
    if deed == "lift" then text = text .. "   ·   " .. (room and lift .. " Aufheben" or "Hände voll") end
    return text
end

-- Name the bag in front with its keys. A car that takes F has its own prompt.
return function(view, fonts)
    local p, inbox = view.me, view.inbox
    if not view.canShop or not window.focused() or inbox.paused or inbox.warning then return end
    local item, room = front(view.world, p, inbox)
    local deed = item and Handle.at(view)
    if not item or deed == "ride" then return end
    local text = keys(view, deed, room)
    if text == "" then return end
    local goal = inbox.errands and inbox.errands.known[item.key]
    text = Goods[item.spot.id].name .. (goal and " für " .. goal.name or "") .. text
    local w, h = window.size()
    local width = math.min(w - 24, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect((w - width)/2, h - 112, width, 38, 10, 0xee142127)
    Panel.label(fonts.bold, text, w/2, h - 93, 15, 0xffc16a, width - 16, "center")
    return true
end
