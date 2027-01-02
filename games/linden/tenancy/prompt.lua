-- What a door or a cupboard of a flat answers to E, and what a free flat costs for whoever stands at its door and has no
-- home yet.
local Access = require("games.linden.klint.homes.access")
local Actions = require("games.linden.economy.actions")
local Gamepad = require("games.linden.gamepad")
local Handle = require("games.linden.handle")
local Money = require("games.linden.economy.money")
local Service = require("games.linden.service")
local Spot = require("games.linden.tenancy.spot")
local hint = require("games.linden.ui.hint")
local rent = require("games.linden.tenancy.rent").quote

local function guidance(view)
    local me, world, homes = view.me, view.world, view.inbox.homes
    if not world or me.z < 10000 or me.state.consume or Actions.handsBusy(me) then return end
    local button = Gamepad.used() and "X" or "E"
    local _, key = Service.at(world, me, {managed = true, players = view.players, inbox = view.inbox})
    if key == "cupboard" then
        return button .. "   ·   " .. (next(homes.keys) and Spot.inside(me) and "Schrank" or "Deine Sachen abholen")
    end
    if key or Spot.inside(me) then return end
    local door = Access.entrance(world, me)
    if not door or homes.keys[door.unit.id] then return end
    local state = homes.city[door.unit.id]
    if state == "locked" then return not world.open[door.id] and button .. "   ·   Klingeln" end
    if state or homes.own then return end
    return ("Freie Wohnung   ·   %d m²   ·   %s für 30 Tage"):format(door.unit.area, Money.format(rent(door.unit)))
end

return function(view, fonts)
    local inbox, me = view.inbox, view.me
    if not inbox or not me or not me.state or not window.focused() or inbox.paused or inbox.warning then return false end
    local text = guidance(view)
    -- The hint of the lock has the place below.
    if text then hint(fonts.bold, text, Handle.at(view) == "lock" and 112 or 64) end
    return text ~= nil and text ~= false
end
