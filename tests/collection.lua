local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local Look = require("games.linden.character.look")
local Collection = require("games.linden.character.collection")
local Ownership = require("games.linden.character.ownership")
local Characters = Game.characters
local Atlas = require("games.linden.island.atlas")
local Ink = require("games.linden.tattoos.codec")
local symbols = require("games.linden.symbols")

-- Released codes end before the first detail. Every later feature owns the next symbol.
local details, plain = {}, Look.neutral()
for i, key in ipairs(Look.fields) do
    if key == "chest" or details[1] then details[#details + 1] = key end
end
local released = Look.encode(plain)
assert(#released == 29 and details[41] == "beardCut" and details[62] == "vestPrint")

-- A code ends with its last chosen feature. Reject a spelled-out neutral rest and unknown choices.
local rest = released
for i, key in ipairs(details) do
    for n = 0, 63 do
        local code = rest .. symbols[n]
        local chosen = n < Look.limits[key] and n + 1 ~= plain[key]
        assert(Look.valid(code) == chosen, key)
        if chosen then
            local look = Look.decode(code)
            for _, other in ipairs(Look.fields) do
                assert(look[other] == (other == key and n + 1 or plain[other]), other)
            end
            assert(Look.encode(look) == code)
        end
    end
    rest = rest .. symbols[plain[key] - 1]
    assert(#rest == 29 + i)
end
assert(not Look.valid(rest .. symbols[1]))

-- Cutting off later features must keep every earlier one, as in a code from before they existed.
local seed = 41
local function pick(count)
    seed = (seed * 48271) % 2147483647
    return seed % count + 1
end
for _ = 1, 400 do
    local look = {}
    for _, key in ipairs(Look.fields) do look[key] = pick(Look.limits[key]) end
    local code = Look.encode(look)
    local copy = Look.decode(code)
    for _, key in ipairs(Look.fields) do assert(copy[key] == look[key], key) end
    local base = look.hair < 12 and 29 or 30
    assert(#code <= base + #details)
    for size = 0, #details do
        local short = code:sub(1, base + size)
        if Look.valid(short) then
            local old = Look.decode(short)
            for i, key in ipairs(details) do assert(old[key] == (i <= size and look or plain)[key], key) end
        end
    end
end

-- Every later feature may grow to 64 choices, in the look as well as in the wardrobe.
for _, key in ipairs(details) do
    local limit = Look.limits[key]
    Look.limits[key] = 64
    for _, n in ipairs({2, 31, 32, 33, 64}) do
        local look = Look.neutral()
        look[key] = n
        assert(Look.decode(Look.encode(look))[key] == n, key)
        if Ownership.slot(key) then
            local owned = Ownership.add(nil, look)
            assert(Ownership.valid(owned) and Ownership.has(owned, key, n) and Ownership.has(owned, key, 1), key)
            assert(not Ownership.has(owned, key, n - 1) == (n > 2) and not Ownership.has(owned, key, 3), key)
        end
    end
    Look.limits[key] = limit
end

local sim = Simulation.new(Game)
local p = assert(sim:join(1, "Local"))
local look = Look.neutral()
look.hair, look.bust, look.chest, look.top = Look.limits.hair, 7, 1, 2
look.neckline, look.liftL, look.liftR = Look.limits.neckline, 1, 5
look.bustL, look.bustR = 5, 2
look.shoeCut, look.shoeColor, look.shoeAccent = 31, 16, 16
look.stockings, look.stockingsCuff = 21, 16
local name = string.rep("ä", 32)
local creation = "start 99 " .. Look.encode(look) .. " " .. name
assert(#creation <= Protocol.requestLimit and Characters.request(sim, p, creation) == "saved")
p = sim.players[1]
local function visit(id)
    local origin = Atlas.targets[id].origin
    local yaw = math.rad(origin.yaw)
    p.x, p.z = origin.x - math.sin(yaw) * 3, origin.z - math.cos(yaw) * 3
end

-- A shop changes the wardrobe, a salon changes the body. Neither operation grants duty clothing.
local oldX, oldZ = p.x, p.z
look.bustR = 4
assert(not Characters.equip(p, Look.encode(look)))
visit("wind")
assert(not Characters.equip(p, Look.encode(look)))
visit("friseur")
assert(Characters.equip(p, Look.encode(look)))
look.bust = 2
assert(Characters.equip(p, Look.encode(look)))
look.top = 23
assert(not Characters.equip(p, Look.encode(look)))
visit("wind")
for _, key in ipairs(Collection.fields) do look[key] = Look.limits[key] end
assert(Characters.equip(p, Look.encode(look)))
p.x, p.z = oldX, oldZ
assert(Ownership.has(p.wardrobe, "top", 2) and Ownership.has(p.wardrobe, "top", look.top))
look.top = 22
assert(not Characters.equip(p, Look.encode(look)))
look.top = 2
assert(Characters.equip(p, Look.encode(look)))
p.state.duty = 1
assert(not Characters.equip(p, Look.encode(look)))
p.state.duty, p.state.walk = nil, 6
local designs = {}
for i = 1, #Ink.regions do designs[i] = Ink.default() end
p.ink = assert(Ink.encode(designs))
local packet = Characters.packet(p, "saved")
local owner = assert(Characters.parse(packet))
assert(owner.code == p.state.look and owner.name == name )
local record = assert(Game.profile.encode(p))
assert(#record <= 2048 and #p.ink == 336)
sim:leave(1)
local nextPlayer = Game.spawn(2, "Local")
assert(Game.profile.restore(sim.world, nextPlayer, {}, record, Game.radius))
assert(nextPlayer.state.look == p.state.look and nextPlayer.wardrobe == p.wardrobe)
assert(nextPlayer.ink == p.ink and nextPlayer.characterName == name and nextPlayer.characterAge == 99)
local legacy = Ownership.initial(Look.encode(Look.neutral()))
assert(#legacy == 54 and Ownership.has(legacy, "bra", 17) and not Ownership.has(legacy, "bra", 16))
print(("%d later features, %d-byte profile, %d-byte owner record"):format(#details, #record, #packet))
