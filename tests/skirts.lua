local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local bodies, rigs = {"male", "female"}, {}
local animated = {"blink1", "speech"}

-- Route both garment libraries through the same fake rig, keeping their own Lua caches.
local function rig(path)
    assert(not rigs[path])
    local function part(_, name, targets, animation)
        assert(animation == animated)
        return {name = name, path = path, back = targets.backEase, tuck = targets.underShirt}
    end
    rigs[path] = {part = part}
    return rigs[path]
end
local library = require("tests.rig_double")(rig)
local env = setmetatable({require = library}, {__index = _G})
local Dresses = setfenv(assert(loadfile("games/linden/character/dresses.lua")), env)()
function env.require(name)
    if name == "games.linden.character.dresses" then return Dresses end
    return library(name)
end
local Skirts = setfenv(assert(loadfile("games/linden/character/skirts.lua")), env)()
local unique = {}
assert(#Skirts.names == 50 and Skirts.names[1] == "Kein Rock")
for _, label in ipairs(Skirts.names) do
    assert(label:find("%S") and not unique[label])
    unique[label] = true
end
for _, look in ipairs({{}, {skirt = 0}, {skirt = 1}, {skirt = #Skirts.names + 1}}) do
    assert(Skirts.fit(look) == nil)
end
assert(next(rigs) == nil)

-- The fit is part of the skirt cache key. Neither it nor the print may leak onto the shorts.
local count = 0
local function check(look)
    local shape = look.build .. look.fitness
    local suffix = "-" .. bodies[look.body] .. ".glb"
    local skirts, dresses = "assets/characters/skirts" .. suffix, "assets/characters/dresses" .. suffix
    if look.skirt >= 49 then skirts = "assets/characters/skirts-street" .. suffix
    elseif look.skirt >= 25 then skirts = "assets/characters/skirts-klint" .. suffix
    elseif look.skirt == 24 then skirts = "assets/characters/skirts-kaje" .. suffix
    elseif look.skirt >= 22 then skirts = "assets/characters/skirts-service" .. suffix end
    local targets = {backEase = 0.3, underShirt = 0.6}
    local parts, texture, legMesh
    local meshes = {}
    local function add(name, file, kind, color, fit, library)
        local skirt = name == "skirt" .. look.skirt
        assert(skirt or name == "danceShorts")
        assert(library == rigs[skirt and skirts or dresses])
        assert(file == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.skirtColor])
        local key = name .. fit
        meshes[key] = meshes[key] or library:part(name, targets, animated)
        parts[#parts + 1] = {mesh = meshes[key], color = color}
        return parts[#parts]
    end
    local function lowerSkin() return texture end
    local function wear(back)
        parts, texture = {{kind = 1, color = 0xe9c5af}, worn = {}}, {}
        local legs = Skirts.fit(look, add, parts, targets, animated, lowerSkin)
        assert(targets.backEase == 0.3 and targets.underShirt == 0.6)
        local cloth, shorts = parts[2], parts[3]
        local variant = look.skirtPrint
        if look.skirt == 49 then variant = Fabrics.style(variant, 40) end
        if look.skirt == 50 then variant = Fabrics.style(variant, 39) end
        assert(#parts == 4 and parts[parts.skirt] == cloth and cloth.variant == variant and shorts.variant == 1)
        assert(cloth.mesh.back == back and cloth.mesh.tuck == 1 - back)
        assert(shorts.mesh == meshes["danceShorts" .. shape] and shorts.mesh.path == dresses)
        assert(shorts.mesh.back == 0.3 and shorts.mesh.tuck == 0.6)
        assert(legs == parts[4] and legs.kind == 1 and not legs.transparent)
        assert(legs.mesh.path == dresses and legs.mesh.name == "dressLegs")
        assert(legs.texture == texture and legs.color == parts[1].color and legs.variant == 0)
        assert(not legMesh or legs.mesh == legMesh)
        legMesh = legs.mesh
        count = count + 1
        return cloth.mesh
    end
    look.top, look.outfit, look.bra = 1, 4, 3
    look.skirtColor, look.skirtPrint = 1, 1
    local tucked = wear(0)
    look.outfit = 8
    local curved = wear(1)
    assert(curved ~= tucked)
    look.outfit, look.top = 4, 5
    assert(curved == wear(1))
    if shape == "54" then
        for dye = 1, #Fabrics.colors do
            for print = 1, #Fabrics.prints do
                look.skirtColor, look.skirtPrint = dye, print
                assert(curved == wear(1))
            end
        end
    end
end

for body = 1, 2 do
    for skirt = 2, #Skirts.names do
        for build = 1, Look.limits.build do
            for fitness = 1, Look.limits.fitness do
                check({body = body, skirt = skirt, build = build, fitness = fitness})
            end
        end
    end
end
require("tests.skirt_motion")
print("PASS skirts | " .. count .. " fits, 49 cuts, two rigs, shared shorts and legs, damped hems")
