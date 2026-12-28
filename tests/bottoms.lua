local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local bodies, rigs = {"male", "female"}, {}
local animated = {"blink1", "speech"}
local cropped = {
    [2] = true, [3] = true, [4] = true, [6] = true, [7] = true, [8] = true,
    [13] = true, [16] = true, [19] = true, [24] = true,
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
assert(Bottoms.names[1] == "Ohne Überhose" and #Bottoms.names == 24)
local unique = {}
for _, label in ipairs(Bottoms.names) do
    assert(label:find("%S") and not unique[label])
    unique[label] = true
end
for _, look in ipairs({{}, {bottom = 0}, {bottom = 1}, {bottom = 25}}) do
    assert(Bottoms.fit(look) == nil)
end
assert(next(rigs) == nil)

-- Alternate skin maps and dyes while keeping the previous meshes alive.
local count = 0
local function check(look)
    local cut, shape = look.bottom, look.build .. look.fitness
    local path = "assets/characters/bottoms-" .. bodies[look.body] .. ".glb"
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
    for dye = 1, #Fabrics.colors do
        for print = 1, #Fabrics.prints do
            look.bottomColor, look.bottomPrint = dye, print
            wear(1)
        end
    end
end

for body = 1, 2 do
    for cut = 2, #Bottoms.names do
        for build = 1, Look.limits.build do
            for fitness = 1, Look.limits.fitness do
                check({body = body, bottom = cut, build = build, fitness = fitness})
            end
        end
    end
end
print("PASS bottoms | " .. count .. " fits, 23 cuts, both rigs, waist selection and cached legs")
