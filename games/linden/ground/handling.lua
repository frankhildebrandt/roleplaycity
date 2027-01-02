local Actions = require("games.linden.economy.actions")
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Moves = require("games.linden.economy.moves")
local Stream = require("games.linden.ground.stream")
local Cupboard = require("games.linden.tenancy.cupboard")
local place = require("games.linden.ground.spot")
-- Opening, filling, laying down and picking up bags that lie in the world. The cupboard of a flat opens like one of them.
local Handling = {}

-- Nobody puts anything down in the water or from the air.
local function grounded(player)
    return not player.state.depth and not player.wading and not player.flight
end

local function text(entry)
    return entry and entry.revision .. "." .. Codec.encode(entry.bag) or "-"
end

-- Whoever has the bag open gets its new content. With a spot, everybody nearby sees it appear or vanish there.
local function tell(exchange, player, key, spot)
    for _, other in pairs(exchange.sim.players) do
        if spot then Stream.tell(exchange, other, key, spot) end
        if other ~= player and other.opened == key then
            exchange.send(other.id, "econ ground " .. text(Handling.opened(exchange, other)))
        end
    end
end

-- The open bag of a player. It closes by itself once it is out of reach.
function Handling.opened(exchange, player)
    local world, key = exchange.sim.world, player.opened
    local entry = key and (exchange.ground:reach(world, player, key) or exchange.tenancy.cupboards:reach(world, player, key))
    player.opened = entry and entry.bag.key
    return entry or nil
end

function Handling.describe(exchange, player)
    return text(Handling.opened(exchange, player))
end

-- Show what a person wants to look into, or only the own things without a name.
function Handling.open(exchange, player, key)
    player.opened = key
    return (not key or Handling.opened(exchange, player)) and "ready" or "gone"
end

-- The entries in the register of firearms for a draft and a copy of a bag on the ground, before anything moves.
local function registered(exchange, player, draft, bag)
    local arms = exchange.police.firearms
    local entries = arms:entries(player, draft)
    if bag then arms:open(entries, bag) end
    return entries
end

-- Book a draft together with a bag on the ground. Only then the numbers of the weapons follow.
local function book(exchange, player, draft, entries, key, spot, bag)
    local failure = exchange.ground:book(player, draft, key, spot, bag)
    if not failure then exchange.police.firearms:hand(player, entries, bag) end
    return failure
end

-- The same for what changed inside of an open bag or cupboard.
local function exchanged(exchange, player, draft, entries, entry, bag)
    if entry.spot then return book(exchange, player, draft, entries, bag.key, entry.spot, bag) end
    local failure = exchange.tenancy:store(player, draft, entry, bag)
    if not failure then exchange.police.firearms:hand(player, entries, bag) end
    return failure
end

-- Let a draft reach into the open bag. Returns that bag and the registered weapons in both. The City Hall only hands
-- things out, so its stores are sealed.
function Handling.attach(exchange, player, draft)
    local entry = Handling.opened(exchange, player)
    if not entry then return end
    draft.ground = Bags.copy(entry.bag)
    draft.ground.sealed = not entry.spot and Cupboard.collects(player)
    return entry, registered(exchange, player, draft, draft.ground)
end

-- Whether a request rests on an older view of the open bag.
function Handling.stale(entry, revision)
    return entry and revision ~= "" and revision ~= tostring(entry.revision)
end

-- Book a draft that may have changed the open bag. Two people with the same bag open cannot take the same thing. Two
-- pistols that change places leave the same content behind, and only the register knows the difference.
function Handling.settle(exchange, player, draft, entry, revision, commit, arms)
    local bag = draft.ground
    draft.ground = nil
    if not bag or Codec.encode(bag) == Codec.encode(entry.bag) then
        if not commit(exchange.sim, player, draft) then return "error" end
        if bag then exchange.police.firearms:hand(player, arms, bag) end
        return
    end
    if revision ~= tostring(entry.revision) then return "changed" end
    local failure = exchanged(exchange, player, draft, arms, entry, bag)
    if not failure then tell(exchange, player, bag.key) end
    return failure
end

local function lay(exchange, player, draft, here, key, slot)
    local bag, root = Actions.container(draft, here, key)
    if not bag then return root end
    if root == "ground" then return "carry" end
    local thing = bag.slots[slot]
    if not thing then return "missing" end
    if not thing.slots then return "loose" end
    local arms = registered(exchange, player, draft)
    Bags.take(bag, slot)
    local spot = place(exchange.sim.world, player, exchange.ground:spots(player.x, player.z))
    if not spot then return "tight" end
    exchange.ground:distinguish(thing, spot, Stream.radius)
    local failure = book(exchange, player, draft, arms, thing.key, spot, thing)
    if not failure then tell(exchange, player, thing.key, spot) end
    return failure or "laid"
end

-- Without a target the bag goes where it is worn, or into a free hand.
function Handling.lift(exchange, player, draft, here, key, to, slot)
    if not grounded(player) then return "busy" end
    local entry = exchange.ground:reach(exchange.sim.world, player, key)
    if not entry then return "gone" end
    draft.ground = nil
    local target, status = Actions.container(draft, here, to)
    if not target then return status end
    local bag = Bags.copy(entry.bag)
    local arms = registered(exchange, player, draft, bag)
    status = Moves.lift(draft, bag, target, slot)
    if status ~= "lifted" then return status end
    local failure = book(exchange, player, draft, arms, key, entry.spot)
    if not failure then tell(exchange, player, key, entry.spot) end
    return failure or status
end

-- Answer the two actions that move a whole bag between a person and the world. Nothing for any other action.
function Handling.request(exchange, player, draft, here, action)
    local key, slot = action:match("^lay ([%w_%-]+) ([1-9]%d?%d?)$")
    if key then return grounded(player) and lay(exchange, player, draft, here, key, tonumber(slot)) or "busy" end
    local name, to, field = action:match("^lift ([%w_%-]+) ([%w_%-]+) (%d%d?%d?)$")
    if name then return Handling.lift(exchange, player, draft, here, name, to, tonumber(field)) end
end

return Handling
