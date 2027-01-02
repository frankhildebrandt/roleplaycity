local Corvane = require("games.linden.character.corvane")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local bodies = {"male", "female"}
local waists = {"waistJeans", "waistDenim", "waistSuit", "waistDenim", "waistDenim", "waistDenim",
                "waistWork", "waistShorts"}

-- Every third library part carries loose trim, and every body hides or shows its waist.
local function sewn(_, name)
    return not name:find("Trim") or tonumber(name:match("%d+$")) % 3 == 0
end

-- Capture morphs when the mesh is created, including the temporary fit under a shirt.
local function rig(path)
    local function part(_, name, targets, animated)
        assert(animated[1] == "blink1")
        return {
            path = path, name = name, build = targets.build, fitness = targets.fitness,
            tuck = targets.underShirt, back = targets.backEase, rolled = targets.rolledWaist,
        }
    end
    return {part = part, has = sewn}
end

local env = setmetatable({require = require("tests.rig_double")(rig)}, {__index = _G})
local Underwear = setfenv(assert(loadfile("games/linden/character/underwear.lua")), env)()

local function catalogue(names, count)
    assert(names[1] == "Grundschicht" and #names == count)
    local seen = {}
    for _, name in ipairs(names) do
        assert(name:find("%S") and not seen[name])
        seen[name] = true
    end
end

-- Height of the hem above the pelvis for each top in use. The first two reach the elastic of high briefs.
local hems = {[2] = 0.07, [4] = 0.05, [20] = -0.1, [50] = 0.13}

-- Keep the caches live across switches between a matching set and one separate.
local clothes = {}
local function check(look, hidden)
    local top, bottom = look.bra > 1 and not hidden, look.briefs > 1
    local onePiece = Corvane.body(look.bra)
    local lower = onePiece and look.bra or look.briefs
    local bare = top and look.bra == 17
    local masked = bare and look.body == 2
    local separate = not top and ((look.top or 1) > 1 or (look.vest or 1) > 1)
    local under = separate and look.bra > 1 and look.bra ~= 17
    local tone, texture, mask = 0xe9c5af, {}, {}
    local masks, skins = 0, 0
    local parts = {{kind = 1, color = tone}, worn = {}}
    if hems[look.top] then
        parts.worn.top = {mesh = {hem = function() return hems[look.top] end}}
    end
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
    assert(targets.underShirt == nil and targets.backEase == nil and targets.rolledWaist == nil)
    assert(bottom and legs == parts[#parts] or not bottom and legs == nil)
    local worn = {}
    for i = 2, #parts do
        local part = parts[i]
        local mesh = part.mesh
        local slot, id = mesh.name:match("^(%a+)(%d+)$")
        local ownLower = onePiece and tonumber(id) == look.bra and slot ~= "braTrim"
        local first = (ownLower or slot == "bra" or slot == "braTrim" or slot == "torso") and 24 or 19
        local added = id and tonumber(id) >= first and tonumber(id) <= first + 2
        local expected = added and "assets/characters/underwear-shifts-" .. bodies[look.body] .. ".glb" or path
        local klint = first == 24 and 28 or 42
        local row = id and Corvane.cuts[first == 24 and "bra" or "briefs"][tonumber(id)]
        if mesh.name:match("^bodywaist") then
            expected = "assets/characters/corvane-waist-" .. bodies[look.body] .. ".glb"
        elseif row then
            expected = "assets/characters/" .. row.pack .. "-" .. bodies[look.body] .. ".glb"
        elseif id and tonumber(id) >= (first == 24 and 103 or 123) then
            expected = "assets/characters/underwear-atelier-" .. bodies[look.body] .. ".glb"
        elseif first == 19 and id and tonumber(id) >= 117 then
            expected = "assets/characters/underwear-briefs-" .. bodies[look.body] .. ".glb"
        elseif id and tonumber(id) >= klint then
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
            local variant = masked and mesh.name == "torsoBare" and -128 or 0
            assert(part.texture == texture and part.color == tone and part.variant == variant)
        else
            assert(part.kind == 15)
            local slot = onePiece and "bra" or mesh.name:match("^%l+")
            assert(part.variant == look[slot .. "Print"])
            assert(part.color == Fabrics.palette[look[slot .. "Color"]])
        end
        worn[mesh.name] = part
    end
    local torsoName = bare and "torsoBare" or "torso" .. look.bra
    if top then
        assert((worn["bra" .. look.bra] == nil) == bare)
        assert(worn[torsoName] and worn.arms)
        assert(targets.opening == Underwear.openings[look.bra])
        assert(worn[torsoName].mesh.back == (bottom and 0 or 1))
        local expected = look.bottom == 2 and "waist" or waists[look.trousers] or "waist"
        assert(Underwear.waist(look) == expected)
        assert(bottom or worn[expected] or onePiece and worn["body" .. expected])
    else
        assert((worn["bra" .. look.bra] ~= nil) == under and not worn.arms)
        assert(not worn[torsoName] and not targets.opening)
    end
    if bottom then
        assert(legs.kind == 1 and legs == worn["legs" .. lower])
        local tucked = not top and (not separate or look.vest == 2 or look.top == 20)
        local back = separate and not tucked and look.top ~= 50 and 1 or 0
        local tuck = tucked and 1 or 0
        local rolled = separate and not onePiece and lower >= 22 and (look.top == 2 or look.top == 4) or nil
        for _, name in ipairs({"briefs", "waist", "legs"}) do
            local mesh = worn[name .. lower].mesh
            assert(mesh.tuck == tuck and mesh.back == back and mesh.rolled == rolled)
            assert(parts.hips.underShirt == tuck and parts.hips.backEase == back and parts.hips.rolled == rolled)
        end
    end
    local upper = bare and 2 or top and 3 or under and 1 or 0
    local loose = not separate and (look.jacket or 1) == 1
    local trims = 0
    for slot, shown in pairs({bra = top, briefs = bottom}) do
        local cut = slot == "briefs" and lower or look[slot]
        local trim = worn[slot .. "Trim" .. cut]
        local sold = not bare or slot == "briefs"
        assert((trim ~= nil) == (shown and loose and sold and cut % 3 == 0))
        trims = trims + (trim and 1 or 0)
    end
    assert(#parts == 1 + upper + trims + (bottom and 3 or (top or under and onePiece) and 1 or 0))
end

-- A missing studio mask must never substitute the ordinary skin or mutate the outfit.
local function missingMask(mask, body, studio)
    local parts, targets = {{}}, {}
    local ok, err = pcall(Underwear.fit, {body = body, studio = studio, bra = 17}, nil, parts, targets, {}, nil, true, true, mask)
    assert(not ok and err:find("tattoo mask") and #parts == 1 and not next(targets))
end

catalogue(Underwear.bras, 400)
assert(Underwear.openings[17] == require("games.linden.character.torso").cups)
catalogue(Underwear.briefs, 307)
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
missingMask(nil, 1, true)
missingMask(function() return nil end, 2, true)
Underwear.bareMode = 1
missingMask(nil, 2)
missingMask(function() return nil end, 2)
Underwear.bareMode = 2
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

-- Exercise all bare upper-body modes: 1 = stylised (torsoBare + mask), 2 = default (body 2 minimal bandeau on torsoBare), 3 = natural.
for mode = 1, 3 do
    Underwear.bareMode = mode
    for body = 1, 2 do
        local look = {
            body = body, build = 5, fitness = 4, bra = 17, briefs = 5,
            braColor = 1, briefsColor = 1, braPrint = 1, briefsPrint = 1,
        }
        local natural = mode == 3 or mode == 2 and body == 1
        local stylised = mode == 1
        local minimal = mode == 2 and body == 2
        assert(Underwear.natural(look) == natural)
        assert(not Underwear.natural({body = body, studio = true}))
        local tone, texture, mask = 0xe9c5af, {}, {}
        local parts = {{kind = 1, color = tone}, worn = {}}
        local targets = {build = look.build, fitness = look.fitness}
        local function add(name, file, kind, color, shape, library)
            local part = {mesh = library:part(name, targets, {"blink1"}), color = color, kind = kind}
            parts[#parts + 1] = part
            return part
        end
        Underwear.fit(look, add, parts, targets, {"blink1"}, function() return texture end, true, true, function() return mask end)
        local torso, arms = parts[2], parts[3]
        assert(torso.mesh.name == "torsoBare")
        assert(torso.kind == (stylised and 17 or 1) and arms.kind == torso.kind)
        assert(torso.texture == (stylised and mask or texture))
        assert(torso.variant == (minimal and -128 or 0) and arms.variant == 0)
        -- Studio always stays stylised on torso17 regardless of bareMode.
        local studioLook = {
            studio = true, body = body, build = 5, fitness = 4, bra = 17, briefs = 5,
            braColor = 1, briefsColor = 1, braPrint = 1, briefsPrint = 1,
        }
        local studioParts = {{kind = 1, color = tone}, worn = {}}
        local function addStudio(name, file, kind, color, shape, library)
            local part = {mesh = library:part(name, targets, {"blink1"}), color = color, kind = kind}
            studioParts[#studioParts + 1] = part
            return part
        end
        Underwear.fit(studioLook, addStudio, studioParts, targets, {"blink1"}, function() return texture end, true, true, function() return mask end)
        assert(studioParts[2].mesh.name == "torso17" and studioParts[2].kind == 17 and studioParts[2].texture == mask)
    end
end
Underwear.bareMode = 2
