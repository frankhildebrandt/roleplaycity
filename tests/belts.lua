local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local bodies, rigs = {"male", "female"}, {}

local function rig(path)
    assert(not rigs[path])
    rigs[path] = {}
    return rigs[path]
end

local env = setmetatable({Rig = {new = rig}}, {__index = _G})
local Belts = setfenv(assert(loadfile("games/linden/character/belts.lua")), env)()
assert(Belts.names[1] == "Ohne Gürtel" and #Belts.names == 30)
local names = {}
for _, label in ipairs(Belts.names) do
    assert(label:find("%S") and not names[label])
    names[label] = true
end

-- A saved belt stays dormant until there is a waistband to support it.
for _, look in ipairs({{}, {belt = 0}, {belt = 1}, {belt = 31}, {belt = 2, trousers = 8, briefs = 3},
                       {belt = 2, trousers = 8, bottom = 1, shorts = 1, skirt = 1, stockings = 6}}) do
    assert(Belts.fit(look) == nil)
end
assert(next(rigs) == nil)

-- Capture the transient shape at the instant the wardrobe requests a mesh.
local count = 0
local function check(look, prefix, key, covered)
    local pack = look.belt >= 29 and "belts-hakenort-" or look.belt >= 27 and "belts-vintage-"
        or look.belt >= 22 and "belts-quarter-" or "belts-"
    local path = "assets/characters/" .. pack .. bodies[look.body] .. ".glb"
    local parts, targets = {}, {backEase = 0.6, underTop = 0.4}
    if key then targets[key] = 0.25 end
    local function add(name, file, kind, color, shape, library)
        assert(name == prefix .. look.belt and library and library == rigs[path])
        assert(file == Fabrics.texture and kind == 18 and color == Fabrics.palette[look.beltColor])
        assert(shape == look.build .. look.fitness .. (key or "") .. (covered and "underTop" or ""))
        assert((not key or targets[key] == 1) and targets.underTop == (covered and 1 or 0))
        parts[#parts + 1] = {}
        return parts[#parts]
    end
    Belts.fit(look, add, parts, targets, {})
    assert(#parts == 1 and parts[1].accent == Fabrics.palette[look.buckleColor])
    assert(parts[1].variant == 2 or parts[1].variant == 7 or parts[1].variant == 9)
    assert(targets.backEase == 0.6 and targets.underTop == 0.4 and (not key or targets[key] == 0.25))
    count = count + 1
end

local waists = {[1] = "waistJeans", [3] = "waistSuit", [7] = "waistWork"}
for body = 1, 2 do
    for cut = 2, #Belts.names do
        local look = Look.neutral()
        look.body, look.belt, look.beltColor, look.buckleColor = body, cut, 6, 2
        look.outfit, look.top = 8, 5
        for trousers = 1, 7 do
            look.trousers = trousers
            check(look, "beltClassic", waists[trousers])
        end
        look.trousers, look.bottom = 8, 7
        check(look, "belt", "highRise")
        look.shorts = 3
        check(look, "belt", "lowRise")
        look.shorts = 2
        check(look, "belt")
        for shorts = 4, 8 do
            look.shorts = shorts
            check(look, "belt", "highRise")
        end
        look.shorts, look.bottom, look.skirt = 1, 1, 2
        check(look, "belt")
        look.skirt, look.top, look.outfit, look.bottom = 1, 1, 4, 12
        check(look, "belt", "underShirt")
        look.bottom, look.trousers, look.vest = 1, 3, 2
        check(look, "belt", "underShirt")
        look.outfit = 8
        check(look, "beltClassic", "waistSuit", true)
        look.top, look.vest = 22, 1
        check(look, "beltClassic", "waistSuit", true)
        look.bottom, look.trousers = 12, 8
        check(look, "belt", "lowRise", true)
        for top = 66, 67 do
            look.top, look.vest = top, 1
            check(look, "belt", "lowRise")
            look.vest = 2
            check(look, "belt", "lowRise", true)
        end
        look.vest = 1
        look.top = 1
        look.bra = 3
        check(look, "belt", "lowRise")
        look.bottom = 14
        for dye = 1, #Fabrics.palette do
            look.beltColor, look.buckleColor = dye, #Fabrics.palette + 1 - dye
            check(look, "belt")
        end
        for build = 1, Look.limits.build do
            for fitness = 1, Look.limits.fitness do
                look.build, look.fitness = build, fitness
                check(look, "belt")
            end
        end
    end
end
print("PASS belts | " .. count .. " fits, 29 designs, two rigs, separate dyes, trousers, shorts and skirt")
