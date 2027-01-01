local Corvane = require("games.linden.character.corvane")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Tailoring = require("games.linden.character.tailoring")
local Denim = require("tests.street_denim")
local bodies, rigs = {"male", "female"}, {}
local animated = {"blink1", "speech"}
local cropped = {
    [2] = true, [3] = true, [4] = true, [6] = true, [7] = true, [8] = true,
    [13] = true, [16] = true, [19] = true, [24] = true,
    [36] = true, [38] = true, [39] = true, [40] = true, [41] = true, [47] = true,
    [51] = true, [52] = true, [59] = true,
    [102] = true, [110] = true, [113] = true, [115] = true, [117] = true, [121] = true, [123] = true,
    [132] = true, [133] = true, [134] = true, [136] = true, [139] = true, [140] = true,
    [142] = true, [144] = true, [147] = true, [151] = true, [153] = true, [157] = true, [158] = true,
    [160] = true, [161] = true, [162] = true, [163] = true, [172] = true,
}

-- Capture the exact morphs at mesh creation, including the temporary waist adjustments.
local function rig(path)
    assert(not rigs[path])
    local function part(_, name, targets, animation)
        assert(animation == animated)
        return {
            path = path, name = name, shape = targets.shape,
            back = targets.backEase, tuck = targets.underShirt, flat = targets.overWaist,
        }
    end
    rigs[path] = {part = part}
    return rigs[path]
end

local library = require("tests.rig_double")(rig)
local env = setmetatable({require = library}, {__index = _G})
local Tailoring = setfenv(assert(loadfile("games/linden/character/tailoring.lua")), env)()
function env.require(name)
    if name == "games.linden.character.tailoring" then return Tailoring end
    return library(name)
end
local Bottoms = setfenv(assert(loadfile("games/linden/character/bottoms.lua")), env)()
assert(Bottoms.names[1] == "Ohne Überhose" and #Bottoms.names == 199)
assert(Bottoms.names[96] == "Sattelholz · Westernjeans" and Bottoms.names[173] == "Nachtfahrt · Fransenshorts")
assert(Bottoms.names[70] == "Zollsiegel · Einsatzcargo" and Bottoms.names[71] == "Kontobuch · Anzughose")
assert(Bottoms.names[24] == "Fächer-Culotte" and Bottoms.names[25] == "Mom-Jeans")
assert(Bottoms.names[50] == "Puddle-Jeans" and Look.limits.bottom == #Bottoms.names)
-- These two released codes select the layered running shorts and the last original cut.
for cut, code in pairs({
    [4] = "d002070VVVVVVOOOOOJ0000000000330222220000000000000003E_",
    [24] = "d002070VVVVVVOOOOOJ000000000033022222000000000000000NE_",
}) do
    local old = Look.decode(code)
    assert(old.bottom == cut and old.body == 2 and old.bottomColor == 15 and old.bottomPrint == 64)
    assert(Look.encode(old) == code)
end
local unique = {}
for _, label in ipairs(Bottoms.names) do
    assert(label:find("%S") and not unique[label])
    unique[label] = true
end
for _, look in ipairs({{}, {bottom = 0}, {bottom = 1}, {bottom = #Bottoms.names + 1}}) do
    assert(Bottoms.fit(look) == nil)
end
assert(next(rigs) == nil)

-- Alternate skin maps and dyes while keeping the previous meshes alive.
local count = 0
local function check(look)
    local cut, shape = look.bottom, look.build .. look.fitness
    local street = Denim[cut]
    local prefix = street and (street.pack or "street-bottoms-") or cut >= 97 and ("bottoms-klint-%d-"):format(1 + math.floor((cut - 97) / 19))
        or cut >= 71 and "bottoms-sielkante-" or cut >= 65 and "bottoms-kaje-"
        or cut >= 61 and "bottoms-yard-" or cut >= 51 and "bottoms-night-"
        or cut >= 25 and "bottoms-extra-" or "bottoms-"
    local row = Corvane.cuts.bottom[cut]
    if row then prefix = row.pack .. "-" end
    local path = "assets/characters/" .. prefix .. bodies[look.body] .. ".glb"
    local clothName = street and street.name or "bottom" .. cut
    local legsName = street and street.legs and street.name .. "Legs" or (row and row.cropped or cropped[cut]) and "bottomLegs" .. cut
    local targets = {shape = shape, underShirt = 0.3, backEase = 0.6}
    local parts, texture, legMesh
    local clothes = {}
    local function add(name, file, kind, color, fit, library)
        local suffix = #parts == 1 and "" or street[#parts - 1].suffix
        assert(name == clothName .. suffix and library == rigs[path])
        assert(file == Fabrics.texture and kind == 15)
        assert(fit == shape .. targets.backEase .. (targets.overWaist and "flat" or targets.snugWaist and "snug" or ""))
        local key = street and name .. fit or fit
        clothes[key] = clothes[key] or library:part(name, targets, animated)
        parts[#parts + 1] = {mesh = clothes[key], color = color, texture = file, kind = kind}
        return parts[#parts]
    end
    local function lowerSkin()
        assert(legsName)
        return texture
    end
    local function wear(back, flat)
        parts, texture = {{kind = 1, color = 0xe9c5af}, worn = {}}, {}
        local legs = Bottoms.fit(look, add, parts, targets, animated, lowerSkin)
        assert(targets.underShirt == 0.3 and targets.backEase == 0.6 and targets.overWaist == nil)
        local nextPart = 3
        if street then
            nextPart = Denim.check(look, parts, 2)
        else
            assert(parts[2].variant == Tailoring.cloth(look, "bottom") and not parts[2].transparent)
            assert(parts[2].color == Fabrics.palette[look.bottomColor])
        end
        for i = 2, nextPart - 1 do
            local mesh = parts[i].mesh
            assert(mesh.back == back and mesh.tuck == 1 - back and mesh.shape == shape)
            assert(flat == nil or mesh.flat == flat)
        end
        if legsName then
            assert(#parts == nextPart and parts[nextPart] == legs and legs.kind == 1 and not legs.transparent)
            assert(legs.texture == texture and legs.color == parts[1].color and legs.variant == 0)
            assert(legs.mesh.path == path and legs.mesh.name == legsName and legs.mesh.shape == shape)
            assert(not legMesh or legs.mesh == legMesh)
            legMesh = legs.mesh
        else
            assert(#parts == nextPart - 1 and legs == nil)
        end
        count = count + 1
    end
    look.jacket, look.top, look.outfit, look.bra, look.coat = 1, 1, 4, 3, nil
    look.bottomColor, look.bottomPrint = 1, 1
    wear(0, true)
    look.outfit = 8
    wear(1, false)
    look.jacket = 2
    wear(1)
    look.jacket, look.coat = 1, 2
    wear(1)
    look.outfit, look.top = 4, 5
    wear(1, false)
    look.top = 20
    wear(1, true)
    look.top = 66
    wear(1, false)
    look.vest = 2
    wear(1, true)
    look.vest, look.top = 1, 84
    wear(1, false)
    look.top = 5
    look.coat, look.jacket = 1, 2
    wear(1)
    look.jacket = 1
    if street then
        for top = 2, Look.limits.top do
            look.top = top
            wear(cut == 173 and top == 223 and 0.72 or 1)
        end
        look.top = 5
        if cut == 176 then
            for pattern = 1, Look.limits.boxerPattern do
                look.boxerPattern = pattern
                wear(1)
            end
        end
    end
    -- Cover every new material on every cut. Retain the full original matrix on every shape.
    local reference = look.build == 5 and look.fitness == 4
    for dye = 1, reference and #Fabrics.colors or 16 do
        for print = 1, reference and #Fabrics.prints or 64 do
            look.bottomColor, look.bottomPrint = dye, print
            wear(1)
        end
    end
end

for body = 1, 2 do
    for cut = 2, #Bottoms.names do
        local look = Look.neutral()
        look.body, look.bottom, look.bottomColor, look.bottomPrint = body, cut, 16, 64
        local code = Look.encode(look)
        assert(Look.decode(code).bottom == cut and Look.encode(Look.decode(code)) == code)
        for build = 1, Look.limits.build do
            for fitness = 1, Look.limits.fitness do
                check({body = body, bottom = cut, build = build, fitness = fitness})
            end
        end
        if cut == 24 then assert(not rigs["assets/characters/bottoms-extra-" .. bodies[body] .. ".glb"]) end
        if cut == 96 then assert(not rigs["assets/characters/street-bottoms-" .. bodies[body] .. ".glb"]) end
    end
end
print("PASS bottoms | " .. count .. " fits, 197 cuts, both rigs, waist selection, recessed fasteners, denim layers and cached legs")
