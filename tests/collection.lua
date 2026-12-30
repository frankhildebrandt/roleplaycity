local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local Torso = require("games.linden.character.torso")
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
for i = 1, 70 do
    local key = details[i]
    for n = 0, 63 do
        local code = rest .. symbols[n]
        local chosen = n < (Torso.legacy[key] or Look.limits[key]) and n + 1 ~= plain[key]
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

-- Fine controls survive restarts and use their own encoding only between or beyond the old stops.
local spaciousTorso = {}
for _, key in ipairs(Torso.spacious) do spaciousTorso[key] = true end
for key, scale in pairs(Torso.scale) do
    local draft = Look.neutral()
    for step = 0, (Look.limits[key] - 1) * scale do
        draft[key] = 1 + step / scale
        local code = Look.encode(draft)
        if spaciousTorso[key] then
            assert((code:sub(30, 30) == symbols[54]) == (draft[key] ~= plain[key]), key)
        else
            local fine = step % scale ~= 0 or draft[key] > (Torso.legacy[key] or 5)
            assert((code:sub(30, 30) == symbols[61]) == fine, key)
        end
        assert(Look.valid(code) and Look.decode(code)[key] == draft[key], key)
        assert(Look.encode(Look.decode(code)) == code)
    end
end

-- This fully dressed profile and its inventory were captured before expanding the two cut fields.
local previous = "LMvUNfnFWgxDN5MkEcB3avEJavEevp_pCOocF5VWO3KGg6wRODpO3x_qbmLuD-p5LnTizqAHOLbzE2Hxess0c0A5Vb7WPLP74omWqy7Y4GUS7mTwV6u4e2Ks1G"
local saved = Look.decode(previous)
assert(saved.coat == 53 and saved.shoeCut == 47 and saved.glovesColor == 129 and saved.coatClosure == 1)
assert(Look.encode(saved) == previous)
local oldRecord = Ownership.initial(previous)
local checksum = 0
for i = 1, #oldRecord do checksum = (checksum*131 + oldRecord:byte(i)) % 2147483647 end
assert(#oldRecord == 2012 and checksum == 1307794820 and Ownership.valid(oldRecord))
assert(Ownership.has(oldRecord, "coatClosure", 2))
saved.coatClosure = 2
assert(Ownership.accept(oldRecord, Look.decode(previous), saved, false, false))
assert(Ownership.add(oldRecord, saved) == oldRecord)
assert(Look.decode(Look.encode(saved)).coatClosure == 2)

-- Accepted prefixes must have a unique representation even when the last symbol spans two fields.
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
    assert(#code + 13 <= Protocol.stateLimit and Look.encode(copy) == code)
    for size = base, #code do
        local short = code:sub(1, size)
        if Look.valid(short) then assert(Look.encode(Look.decode(short)) == short) end
    end
end

-- A high palette entry cannot change the ownership bits of the adjacent cut or the old palette.
local freeFit = {mascotHead = true, coatClosure = true}
for _, key in ipairs(Collection.fits) do freeFit[key] = true end
for _, key in ipairs(details) do
    for _, n in ipairs({2, 31, 32, 33, 64, 65, 66, 103, 127, 128, 129, 147, 148}) do
        if n <= Look.limits[key] then
            local draft = Look.neutral()
            draft[key] = n
            local code = Look.encode(draft)
            assert(Look.decode(code)[key] == n, key)
            if Ownership.slot(key) then
                local owned = Ownership.add(nil, draft)
                assert(Ownership.valid(owned) and Ownership.has(owned, key, n) and Ownership.has(owned, key, 1), key)
                if n > 2 and not freeFit[key] then assert(not Ownership.has(owned, key, n-1), key) end
                for _, other in ipairs(Collection.fields) do
                    if other ~= key and n > 64 then assert(not Ownership.has(owned, other, 64), other) end
                end
            end
        end
    end
end
-- A released full suit includes its own hood, even if the owner takes it off first.
for suit = 17, 19 do
    local old = Look.neutral()
    old.costume = suit
    local owned = Ownership.initial(Look.encode(old))
    for value = 1, 5 do
        assert(Ownership.has(owned, "mascotHead", value) == (value <= 2 or value == suit - 14))
    end
end

local high = Look.neutral()
for _, key in ipairs(Look.fields) do high[key] = Look.limits[key] end
local encoded = Look.encode(high)
assert(#encoded + 13 <= Protocol.stateLimit and Look.encode(Look.decode(encoded)) == encoded)
for _, suffix in ipairs({"_", "_0", "_1", "__0", string.rep("_", 98)}) do
    assert(not Look.valid(released .. suffix))
end
assert(not Look.valid(encoded .. "0") and not Look.valid(encoded:sub(1,-2) .. "!"))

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
look.coatClosure = 1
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
assert(#record <= require("engine.profiles").limit and #p.ink == 336)
sim:leave(1)
local nextPlayer = Game.spawn(2, "Local")
assert(Game.profile.restore(sim.world, nextPlayer, {}, record, Game.radius))
assert(nextPlayer.state.look == p.state.look and nextPlayer.wardrobe == p.wardrobe)
assert(nextPlayer.ink == p.ink and nextPlayer.characterName == name and nextPlayer.characterAge == 99)
local legacy = Ownership.initial(Look.encode(Look.neutral()))
assert(#legacy == 54 and Ownership.has(legacy, "bra", 17) and not Ownership.has(legacy, "bra", 16))
print(("%d later features, %d-byte profile, %d-byte owner record"):format(#details, #record, #packet))
require("tests.outfit_codes")
require("tests.quarter_wardrobe")(sim.world)
