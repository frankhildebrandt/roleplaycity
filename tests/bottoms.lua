local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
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
            back = targets.backEase, tuck = targets.underShirt,
        }
    end
    rigs[path] = {part = part}
    return rigs[path]
end

local env = setmetatable({Rig = {new = rig}}, {__index = _G})
local Bottoms = setfenv(assert(loadfile("games/linden/character/bottoms.lua")), env)()
assert(Bottoms.names[1] == "Ohne Überhose" and #Bottoms.names == 172)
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
    local prefix = cut >= 97 and ("bottoms-klint-%d-"):format(1 + math.floor((cut - 97) / 19))
        or cut >= 71 and "bottoms-sielkante-" or cut >= 65 and "bottoms-kaje-"
        or cut >= 61 and "bottoms-yard-" or cut >= 51 and "bottoms-night-"
        or cut >= 25 and "bottoms-extra-" or "bottoms-"
    local path = "assets/characters/" .. prefix .. bodies[look.body] .. ".glb"
    local targets = {shape = shape, underShirt = 0.3, backEase = 0.6}
    local parts, texture, legMesh
    local clothes = {}
    local function add(name, file, kind, color, fit, library)
        assert(name == "bottom" .. cut and library == rigs[path])
        assert(file == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.bottomColor])
        clothes[fit] = clothes[fit] or library:part(name, targets, animated)
        parts[#parts + 1] = {mesh = clothes[fit]}
        return parts[#parts]
    end
    local function lowerSkin()
        assert(cropped[cut])
        return texture
    end
    local function wear(back)
        parts, texture = {{kind = 1, color = 0xe9c5af}}, {}
        local legs = Bottoms.fit(look, add, parts, targets, animated, lowerSkin)
        assert(targets.underShirt == 0.3 and targets.backEase == 0.6)
        local cloth = parts[2]
        assert(cloth.variant == look.bottomPrint and not cloth.transparent)
        assert(cloth.mesh.back == back and cloth.mesh.tuck == 1 - back)
        if cropped[cut] then
            assert(#parts == 3 and parts[3] == legs and legs.kind == 1 and not legs.transparent)
            assert(legs.texture == texture and legs.color == parts[1].color and legs.variant == 0)
            assert(legs.mesh.path == path and legs.mesh.name == "bottomLegs" .. cut and legs.mesh.shape == shape)
            assert(not legMesh or legs.mesh == legMesh)
            legMesh = legs.mesh
        else
            assert(#parts == 2 and legs == nil)
        end
        count = count + 1
    end
    look.jacket, look.top, look.outfit, look.bra, look.coat = 1, 1, 4, 3, nil
    look.bottomColor, look.bottomPrint = 1, 1
    wear(0)
    look.outfit = 8
    wear(1)
    look.jacket = 2
    wear(1)
    look.jacket, look.coat = 1, 2
    wear(1)
    look.outfit, look.top = 4, 5
    wear(1)
    look.coat, look.jacket = 1, 2
    wear(1)
    look.jacket = 1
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
    end
end
print("PASS bottoms | " .. count .. " fits, 171 cuts, both rigs, waist selection and cached legs")
