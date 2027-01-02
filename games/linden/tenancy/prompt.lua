-- What a door, a cupboard or a garage of the city answers to E, and what something free costs for whoever stands at it.
local Access = require("games.linden.klint.homes.access")
local Actions = require("games.linden.economy.actions")
local Boxes = require("games.linden.tenancy.boxes")
local Containers = require("games.linden.tenancy.containers")
local Cupboard = require("games.linden.tenancy.cupboard")
local Gamepad = require("games.linden.gamepad")
local Handle = require("games.linden.handle")
local Leases = require("games.linden.klint.homes.leases")
local Money = require("games.linden.economy.money")
local Service = require("games.linden.service")
local Shutters = require("games.linden.tenancy.shutters")
local Spot = require("games.linden.tenancy.spot")
local hint = require("games.linden.ui.hint")
local rent = require("games.linden.tenancy.rent").quote

-- Somebody with a home needs no second one on their way through the city. Room for things can be useful again and again.
local function offer(homes, unit)
    local own = homes:contracts()
    if #own >= Leases.limit then return end
    if not unit.shelves then
        for _, entry in ipairs(own) do if not entry.unit.shelves then return end end
    end
    return ("%s   ·   %d m²   ·   %s für 30 Tage"):format(unit.category == "garage" and "Freie Garage"
        or unit.shelves and "Freier Container" or "Freie Wohnung", unit.area, Money.format(rent(unit)))
end

-- Why the door of a garage would not close. The server decides, so a look at all the cars a few times per second is enough.
local seen = {}
local function obstacle(view, unit)
    local now = clock.now()
    if seen.unit ~= unit or now >= seen.till then
        seen = {unit = unit, till = now + 0.25, text = Shutters.public(view.world, unit) and "Das Tor schließt nur hinter eigenen Autos"
            or not Shutters.clear(view.world, unit, view.players or {view.me}) and "Das Tor ist blockiert"}
    end
    return seen.text
end

-- The door of a rented garage. From inside everybody can open it. A bag in front takes the key first.
local function shutter(view, button)
    local me, world, homes = view.me, view.world, view.inbox.homes
    local unit, inside = Shutters.near(me)
    local state = unit and homes.city[unit.id]
    if not state or not homes.keys[unit.id] and not (inside and state == "locked") then return end
    if Service.at(world, me, {managed = true, players = view.players, inbox = view.inbox}) then return end
    if state == "locked" then return button .. "   ·   Tor öffnen" end
    return not me.state.cuffs and (obstacle(view, unit) or button .. "   ·   Tor schließen")
end

local function entrance(view, button)
    local me, world, homes = view.me, view.world, view.inbox.homes
    local door = not Spot.inside(me) and Access.entrance(world, me)
    if not door or homes.keys[door.unit.id] then return end
    local state = homes.city[door.unit.id]
    if state == "locked" then return not world.open[door.id] and button .. "   ·   Klingeln" end
    if not state then return offer(homes, door.unit) end
end

local function guidance(view, button)
    local me, world, homes = view.me, view.world, view.inbox.homes
    local store = homes:stores(world, me)[1]
    if store then
        local _, key = Service.at(world, me, {managed = true, players = view.players, inbox = view.inbox})
        if store.key ~= key then return end
        return button .. "   ·   " .. (Cupboard.collects(me) and "Deine Sachen abholen" or store.name:gsub(" %d+$", ""))
    end
    local unit = Boxes.near(me) or Containers.near(me)
    if unit then return not homes.city[unit.id] and offer(homes, unit) end
    return entrance(view, button)
end

return function(view, fonts)
    local inbox, me = view.inbox, view.me
    if not inbox or not inbox.homes or not me or not me.state or not view.world then return false end
    if not window.focused() or inbox.paused or inbox.warning then return false end
    if me.state.consume or Actions.handsBusy(me) then return false end
    local button = Gamepad.used() and "X" or "E"
    local text = shutter(view, button) or guidance(view, button)
    -- The hint of the lock has the place below, the one of a car stands above.
    if text then hint(fonts.bold, text, Handle.at(view) == "lock" and 112 or 64) end
    return text ~= nil and text ~= false
end
