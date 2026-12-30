local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local bodies = {"male", "female"}
local waists = {"waistJeans", "waistDenim", "waistSuit", "waistDenim", "waistDenim", "waistDenim",
                "waistWork", "waistShorts"}

-- Capture morphs when the mesh is created, including the temporary fit under a shirt.
local function rig(path)
    local function part(_, name, targets, animated)
        assert(animated[1] == "blink1")
        return {
            path = path, name = name, build = targets.build, fitness = targets.fitness,
            tuck = targets.underShirt, back = targets.backEase, point = targets.underPoint,
        }
    end
    return {part = part}
end

local env = setmetatable({Rig = {new = rig}}, {__index = _G})
local Underwear = setfenv(assert(loadfile("games/linden/character/underwear.lua")), env)()

local function catalogue(names, count)
    assert(names[1] == "Grundschicht" and #names == count)
    local seen = {}
    for _, name in ipairs(names) do
        assert(name:find("%S") and not seen[name])
        seen[name] = true
    end
end

-- Keep the caches live across switches between a matching set and one separate.
local clothes = {}
local function check(look, hidden)
    local top, bottom = look.bra > 1 and not hidden, look.briefs > 1
    local bare = top and look.bra == 17
    local separate = not top and ((look.top or 1) > 1 or (look.vest or 1) > 1)
    local under = separate and look.bra > 1 and look.bra ~= 17
    local tone, texture, mask = 0xe9c5af, {}, {}
    local masks, skins = 0, 0
    local parts = {{kind = 1, color = tone}}
    local targets = {build = look.build, fitness = look.fitness}
    local animated, path = {"blink1"}, "assets/characters/underwear-" .. bodies[look.body] .. ".glb"
    local function add(name, file, kind, color, shape, library)
        assert(kind == 15 and file == Fabrics.texture)
        local key = look.body .. name .. ":" .. shape
        local mesh = clothes[key] or library:part(name, targets, animated)
        clothes[key] = mesh
        local part = {mesh = mesh, color = color, kind = kind}
        parts[#parts + 1] = part
        return part
    end
    local function lowerSkin()
        skins = skins + 1
        return texture
    end
    local function studioMask()
        masks = masks + 1
        return mask
    end
    local legs = Underwear.fit(look, add, parts, targets, animated, lowerSkin, top, bottom, studioMask)
    assert(masks == 0)
    assert(skins == ((bottom or top) and 1 or 0))
    assert(targets.underShirt == nil and targets.backEase == nil and targets.underPoint == nil)
    assert(bottom and legs == parts[#parts] or not bottom and legs == nil)
    local worn = {}
    for i = 2, #parts do
        local part = parts[i]
        local mesh = part.mesh
        local slot, id = mesh.name:match("^(%a+)(%d+)$")
        local first = (slot == "bra" or slot == "torso") and 24 or 19
        local added = id and tonumber(id) >= first and tonumber(id) <= first + 2
        local expected = added and "assets/characters/underwear-shifts-" .. bodies[look.body] .. ".glb" or path
        local klint = first == 24 and 28 or 42
        if id and tonumber(id) >= klint then
            local pack = 1 + math.floor((tonumber(id) - klint) / 15)
            expected = "assets/characters/underwear-klint" .. pack .. "-" .. bodies[look.body] .. ".glb"
        elseif first == 24 and id == "27" or first == 19 and id == "33" then
            expected = "assets/characters/underwear-service-" .. bodies[look.body] .. ".glb"
        elseif first == 19 and id and tonumber(id) >= 34 then
            expected = "assets/characters/underwear-backbord-" .. bodies[look.body] .. ".glb"
        elseif first == 19 and id and tonumber(id) >= 22 then
            expected = "assets/characters/underwear-briefs-" .. bodies[look.body] .. ".glb"
        end
        assert(not part.transparent and not worn[mesh.name] and mesh.path == expected, mesh.name)
        assert(mesh.build == look.build and mesh.fitness == look.fitness)
        if part.kind == 1 then
            assert(part.texture == texture and part.color == tone and part.variant == 0)
        else
            assert(part.kind == 15)
            local slot = mesh.name:match("^%a+")
            assert(part.variant == look[slot .. "Print"])
            assert(part.color == Fabrics.palette[look[slot .. "Color"]])
        end
        worn[mesh.name] = part
    end
    local torsoName = bare and "torsoBare" or "torso" .. look.bra
    if top then
        assert((worn["bra" .. look.bra] == nil) == bare)
        assert(worn[torsoName] and worn.arms)
        local opening = (bare and look.body == 2) and 1 or Underwear.openings[look.bra]
        assert(targets.opening == opening)
        assert(worn[torsoName].mesh.back == (bottom and 0 or 1))
        local expected = look.bottom == 2 and "waist" or waists[look.trousers] or "waist"
        assert(Underwear.waist(look) == expected)
        assert(bottom or worn[expected])
    else
        assert((worn["bra" .. look.bra] ~= nil) == under and not worn.arms)
        assert(not worn[torsoName] and not targets.opening)
    end
    if bottom then
        assert(legs.kind == 1 and legs == worn["legs" .. look.briefs])
        local tucked = not top and (not separate or look.vest == 2 or look.top == 20)
        local back = separate and not tucked and look.top ~= 50 and 1 or 0
        local tuck = tucked and 1 or look.top == 50 and look.briefs >= 22 and 0.25 or 0
        local point = look.top == 4 and look.briefs >= 22 and 1 or nil
        for _, name in ipairs({"briefs", "waist", "legs"}) do
            local mesh = worn[name .. look.briefs].mesh
            assert(mesh.tuck == tuck and mesh.back == back and mesh.point == point)
        end
    end
    local upper = bare and 2 or top and 3 or under and 1 or 0
    assert(#parts == 1 + upper + (bottom and 3 or top and 1 or 0))
end

catalogue(Underwear.bras, 102)
catalogue(Underwear.briefs, 116)
local klint = require("games.linden.character.klint.underwear")
local counts = {Alltag = 0, Sport = 0, Schlicht = 0, Verspielt = 0, Extravagant = 0}
local seen = {}
for _, item in ipairs(klint) do
    local name, tag, fields = unpack(item)
    local slot = fields.bra and "bra" or "briefs"
    local key = slot .. fields[slot]
    assert(not seen[key] and not (fields.bra and fields.briefs))
    assert(fields[slot] >= (fields.bra and 28 or 42))
    assert((fields.bra and Underwear.bras or Underwear.briefs)[fields[slot]] == name)
    assert(Fabrics.colors[fields[slot .. "Color"]] and Fabrics.prints[fields[slot .. "Print"]])
    local look = Look.neutral()
    for field, value in pairs(fields) do look[field] = value end
    local saved = Look.decode(Look.encode(look))
    for field, value in pairs(fields) do assert(saved[field] == value, name) end
    seen[key], counts[tag] = true, counts[tag] + 1
end
for _, count in pairs(counts) do assert(count == 30) end
assert(Underwear.bras[14] == "Studiocover" and Underwear.bras[15] == "Plunge" and Underwear.bras[16] == "Herzform")
assert(Underwear.bras[17] == "Ohne BH · Stilisiert" and Underwear.bras[18] == "Klebe-BH · Unsichtbar")
assert(Underwear.briefs[14] == "Tanga" and Underwear.briefs[15] == "String-Tanga")

-- Saved before the new cuts, with a different fabric and print on each half.
for bra, code in pairs({[14] = "C002077VVVVVVOOOOOJZ00000000033022222000DB8C7F",
                        [17] = "d002077VVVVVVOOOOOJZ00000000033022222000GB8C7F"}) do
    local old = Look.decode(code)
    assert(old.bra == bra and old.briefs == 13 and Look.encode(old) == code)
    assert(old.braColor == 12 and old.braPrint == 9 and old.briefsColor == 8 and old.briefsPrint == 16)
end
assert(Underwear.waist({trousers = 8, briefs = 2}) == "waist")
assert(Underwear.waist({trousers = 2, briefs = 2}) == "waistDenim")
assert(Underwear.waist({outfit = 8}) == "waistShorts")
for body = 1, 2 do
    for build = 1, 9 do
        for fitness = 1, 7 do
            for bra = 1, #Underwear.bras do
                -- Cross all releases at mid-build. Exercise every separate and every original pair on all 63 shapes.
                local allPairs = build == 5 and fitness == 4 or bra == 1
                local limit = allPairs and #Underwear.briefs or bra <= 27 and 41 or 1
                for briefs = 1, limit do
                    local look = {
                        body = body, build = build, fitness = fitness, bra = bra, briefs = briefs,
                        braColor = 1 + (bra + build) % 16, briefsColor = 1 + (briefs + fitness) % 16,
                        braPrint = 1 + (bra + briefs) % #Fabrics.prints,
                        briefsPrint = 1 + (bra + briefs + 3) % #Fabrics.prints,
                    }
                    check(look)
                    if (bra == 15 or bra >= 17) and briefs == 1 then
                        for trousers = 1, 8 do
                            look.trousers, look.bottom = trousers, 1
                            check(look)
                            look.bottom = 2
                            check(look)
                        end
                    end
                    if bra >= 17 then
                        check(look, true)
                        look.top, look.vest = 2, 1
                        check(look, true)
                        look.top, look.vest = 1, 2
                        check(look, true)
                    end
                    if bra == 1 and briefs > 1 then
                        look.top, look.jacket = 2, 1
                        check(look)
                        look.top = 50
                        check(look)
                        look.top = 20
                        check(look)
                        look.top = 4
                        check(look)
                        look.top = 2
                        look.jacket = 3
                        check(look)
                    end
                end
            end
        end
    end
end

-- Verify breast spacing, extreme push-up bra presets, and corset tailoring round-trips and availability.
local Torso = require("games.linden.character.torso")
local Dressing = require("games.linden.editor.dressing")
local bare = Look.neutral()
bare.body, bare.bra, bare.bustGap = 2, 17, 1
local bareTargets = {}
Torso.bind(bareTargets, bare)
assert(bareTargets.gather == 1)
assert(Torso.braShape(bare) == nil)
assert(Look.decode(Look.encode(bare)).bustGap == 1)

local extremeBra = Look.neutral()
extremeBra.body, extremeBra.bra, extremeBra.braLift, extremeBra.braGather = 2, 15, 8, 7
local braTargets = {}
Torso.bind(braTargets, extremeBra)
assert(braTargets.neckline == 1 and braTargets.gather == 2 and braTargets.cleavage == 1)
local decodedBra = Look.decode(Look.encode(extremeBra))
assert(decodedBra.braLift == 8 and decodedBra.braGather == 7)

local corset = Look.neutral()
corset.body, corset.bra, corset.top, corset.corsetFit = 2, 17, 101, 7
assert(Torso.corsetTop(101) and not Torso.corsetTop(20))
assert(Dressing.available(corset, "corsetFit"))
local corsetTargets = {}
Torso.bind(corsetTargets, corset)
assert(corsetTargets.neckline == 1 and corsetTargets.gather == 2 and corsetTargets.cleavage == 1)
assert(Look.decode(Look.encode(corset)).corsetFit == 7)

local plainTop = Look.neutral()
plainTop.body, plainTop.bra, plainTop.top, plainTop.corsetFit = 2, 17, 20, 7
assert(not Dressing.available(plainTop, "corsetFit"))
assert(Torso.braShape(plainTop) == nil)

