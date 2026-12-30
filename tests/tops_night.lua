local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Tailoring = require("games.linden.character.tailoring")
local loaded, fits = {}, 0

local Tops = require("tests.tailoring_fixture")("tops", function(path)
    assert(not loaded[path], path)
    local rig = {part = function(_, name) return {name = name, path = path} end}
    loaded[path] = rig
    return rig
end)

-- A dye or pattern change must reuse the currently loaded library and preserve the skin layer.
local function fit(look, path)
    local parts, targets = {{color = 0xf2ddcd}, worn = {}}, {}
    local function add(name, file, kind, color, shape, rig)
        assert(name == "top" .. look.top and shape == look.build .. look.fitness and rig == loaded[path])
        assert(file == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.topColor])
        parts[2] = {}
        return parts[2]
    end
    Tops.fit(look, add, parts, targets, {}, function() return "skin" end)
    assert(targets.opening == Tops.openings[look.top] and #parts == 3)
    assert(parts[2].variant == Tailoring.print(look, "top"))
    assert(parts[3].kind == 1 and parts[3].texture == "skin" and not parts[3].transparent)
    assert(parts[3].mesh.path == path and parts[3].mesh.name == "topTrim" .. look.top)
    fits = fits + 1
    return parts[3].mesh
end

-- Change collections twice with the same underlayer and open jacket, then recover the saved look.
local function layers(body, slot, layer)
    local look = Look.neutral()
    look.body = body
    Dressing.set(look, slot, layer)
    Dressing.set(look, "jacket", 3)
    Dressing.set(look, "top", 42)
    look.topColor, look.topPrint, look.topMotif = #Fabrics.colors, #Fabrics.prints, #Fabrics.motifs
    local original = Look.encode(look)
    for cut = 43, 54 do
        Dressing.set(look, "top", cut)
        local code = Look.encode(look)
        look = Look.decode(code)
        assert(look.top == cut and look[slot] == layer and look.jacket == 3 and Look.encode(look) == code)
        Dressing.set(look, "top", 1)
        assert(look[slot] == layer and look.jacket == 3)
    end
    Dressing.set(look, "top", 42)
    assert(Look.encode(look) == original)
end

assert(Tops.names[42] == "Bonbon-Kurzshirt" and Tops.names[43] == "Kettenrücken-Top")
assert(Tops.names[54] == "Cape-Top" and Look.limits.top == #Tops.names)
Tops.fit({top = 1})
assert(not next(loaded))
for body, name in ipairs({"male", "female"}) do
    local suffix = "-" .. name .. ".glb"
    local path = "assets/characters/tops-night" .. suffix
    local look = {body = body, build = 5, fitness = 4, topColor = 1}
    for cut, library in pairs({[25] = "tops", [26] = "separates", [42] = "tops-mode"}) do
        look.top = cut
        fit(look, "assets/characters/" .. library .. suffix)
    end
    assert(not loaded[path])
    for cut = 43, 54 do
        look.top = cut
        local trim = fit(look, path)
        for color = 1, #Fabrics.colors do
            for pattern = 1, #Fabrics.prints do
                look.topColor, look.topPrint = color, pattern
                assert(fit(look, path) == trim)
            end
        end
    end
    layers(body, "bra", 4)
    layers(body, "swimTop", 2)
end
print("PASS tops-night | " .. fits .. " fits, lazy rig loading, dyes, prints and saved layers")
