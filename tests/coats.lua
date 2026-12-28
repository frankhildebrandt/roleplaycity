local Fabrics = require("games.linden.character.fabrics")
local bodies = {"male", "female"}
local loads = {}

-- Use a private environment so this suite also runs without an OpenGL context.
local function rig(path)
    assert(not loads[path])
    loads[path] = true
    local function part(_, name, targets, animated)
        assert(animated[1] == "blink1")
        return {name = name, path = path, build = targets.build, fitness = targets.fitness}
    end
    return {part = part}
end

local Coats = require("tests.tailoring_fixture")("coats", rig)
assert(Coats.names[1] == "Ohne Jacke" and #Coats.names == 22)
local names = {}
for _, label in ipairs(Coats.names) do
    assert(label:find("%S") and not names[label])
    names[label] = true
end
for _, look in ipairs({{}, {coat = 1}, {coat = 0}, {coat = #Coats.names + 1}}) do
    Coats.fit(look)
end
assert(not next(loads))

-- Keep the trim alive across dye changes. A different tattoo still needs a fresh surface.
local function fit(look)
    local targets = {build = look.build, fitness = look.fitness}
    local skin, animated = {}, {"blink1"}
    local parts = {{kind = 1, color = 0xe9c5af}}
    local function add(name, file, kind, color, shape, library)
        assert(name == (Coats.closed[look.coat] and "coat" or "openCoat") .. look.coat and file == Fabrics.texture)
        assert(shape == look.build .. look.fitness and kind == 15)
        local cloth = {mesh = library:part(name, targets, animated), color = color}
        parts[#parts + 1] = cloth
        return cloth
    end
    Coats.fit(look, add, parts, targets, animated, function() return skin end)
    local cloth, trim = parts[2], parts[3]
    assert(cloth.color == Fabrics.palette[look.coatColor] and cloth.variant == look.coatPrint)
    if not Coats.closed[look.coat] then
        assert(#parts == 2 and cloth.mesh.path == "assets/characters/separates-" .. bodies[look.body] .. ".glb")
        return
    end
    assert(#parts == 3)
    assert(trim.kind == 1 and trim.color == parts[1].color and trim.texture == skin and trim.variant == 0)
    assert(trim.mesh.name == "coatTrim" .. look.coat and trim.transparent == false)
    for _, mesh in ipairs({cloth.mesh, trim.mesh}) do
        assert(mesh.path == "assets/characters/coats-" .. bodies[look.body] .. ".glb")
        assert(mesh.build == look.build and mesh.fitness == look.fitness)
    end
    return trim.mesh
end

for body = 1, 2 do
    for cut = 2, #Coats.names do
        local look = {body = body, coat = cut, build = 5, fitness = 4}
        local angle = Coats.collar(look)
        assert(angle > 0 and angle < 1.3)
        look.build = 9
        assert(Coats.collar(look) > angle)
        look.build = 5
        local previous
        for color = 1, #Fabrics.palette do
            for pattern = 1, #Fabrics.prints do
                look.coatColor, look.coatPrint = color, pattern
                local mesh = fit(look)
                assert(not previous or previous == mesh)
                previous = mesh
            end
        end
        for build = 1, 9 do
            for fitness = 1, 7 do
                look.build, look.fitness = build, fitness
                fit(look)
            end
        end
    end
end
print("PASS coats | both rigs, 21 cuts, 63 shapes and 1024 colour/print pairs per cut")
