local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Weapons = require("games.linden.combat.weapons")
local symbols = require("games.linden.symbols")
-- What everybody sees of the things a person wears and holds: one article for each of the four places.
local Gear = {}
local size = 2 * #Luggage.places
-- Follows the places when a pistol looks out of the holster.
local pistol = "P"

-- A holster leaves the grip of a pistol in sight. Whatever else is in there stays as unknown as in any other bag.
local function holstered(bag)
    for _, thing in pairs(bag and bag.slots or {}) do
        if thing.id == "pistol" then return thing.id end
    end
end

-- Read the worn places once after every booking. The state only names what everybody can see.
function Gear.update(player)
    if player.dressed == player.economy then return end
    player.dressed = player.economy
    local gear = {}
    for slot, thing in pairs(player.economy.worn.slots) do gear[Luggage.places[slot]] = thing.id end
    player.state.gear = next(gear) and gear or nil
    player.state.holstered = holstered(player.economy.worn.slots[Luggage.places.hip])
end

-- Whoever holds something can neither carry furniture nor climb. Say so instead of dropping anything.
function Gear.hinders(world, player)
    if not player.economy or Carried.free(player.economy) then return false end
    local exchange = world.exchange
    if exchange and exchange.sim.tick >= (player.nextNotice or 0) then
        player.nextNotice = exchange.sim.tick + 60
        exchange.send(player.id, "econ note hands")
    end
    return true
end

-- A drawn weapon is not in the hand a second time.
local function shown(state, place)
    local id = state.gear[place]
    local weapon = Weapons[state.weapon]
    if weapon and weapon.id == id then return end
    return id and Goods[id].index
end

function Gear.encode(state)
    if not state.gear then return "" end
    local codes, empty = {}, true
    for slot, place in ipairs(Luggage.places) do
        local index = shown(state, place) or 0
        empty = empty and index == 0
        codes[slot] = symbols[math.floor(index / 64)] .. symbols[index % 64]
    end
    local drawn = Weapons[state.weapon]
    if state.holstered and not (drawn and drawn.id == state.holstered) then codes[#codes + 1] = pistol end
    return empty and "" or "::" .. table.concat(codes)
end

-- Cut the worn things off the end of a state. Returns the rest, or nothing if they are broken.
function Gear.read(state, data)
    local rest, codes = data:match("^(.*)::([%w_%-]+)$")
    if not rest then return data end
    local armed = #codes == size + 1 and codes:sub(-1) == pistol
    if #codes ~= size and not armed then return end
    local gear = {}
    for slot, place in ipairs(Luggage.places) do
        local index = symbols.index[codes:byte(2*slot - 1)] * 64 + symbols.index[codes:byte(2*slot)]
        if index > 0 then
            if not Goods[index] then return end
            gear[place] = Goods[index].id
        end
    end
    if not next(gear) or armed and gear.hip ~= "holster" then return end
    state.gear, state.holstered = gear, armed and "pistol" or nil
    return rest
end

return Gear
