local Fabrics = require("games.linden.character.fabrics")
local Groups = require("games.linden.editor.garment_groups")
local Look = require("games.linden.character.look")
local bodies, rigs, beds = {"male", "female"}, {}, {}

local function rig(path)
    assert(not rigs[path])
    rigs[path] = {part = function() return {} end}
    return rigs[path]
end

local function bed(body, covered)
    local result = {body = body, covered = covered, layers = {}}
    function result:add(mesh) self.layers[#self.layers + 1] = mesh end
    beds[#beds + 1] = result
    return result
end

local env = setmetatable({require = require("tests.rig_double")(rig), StrapBed = {new = bed}}, {__index = _G})
local Harness = setfenv(assert(loadfile("games/linden/character/harness.lua")), env)()

-- Every cut has a name of its own, a price and a colour that exists.
assert(#Harness.names == 31 and Look.limits.harness == #Harness.names)
local names = {}
for cut = 1, #Harness.names do
    local label, row = Harness.names[cut], Harness.cuts[cut]
    assert(label:find("%S") and not names[label], label)
    names[label] = true
    assert(cut == 1 or row.price > 0 and row.price % 100 == 0 and Harness.finishes[row.finish], label)
    assert(cut == 1 or Fabrics.palette[row.color] and Fabrics.palette[row.metal], label)
    assert(cut == 1 or Groups.brands.harness[cut] == "Thornbuckle", label)
end

-- Every arrangement of the wardrobe offers each cut once.
for _, rows in ipairs({Groups.harness, Groups.occasions.harness, Groups.collections.harness}) do
    local seen, count = {}, 0
    for _, row in ipairs(rows) do
        for _, id in ipairs(row.ids) do
            assert(not seen[id])
            seen[id], count = true, count + 1
        end
    end
    assert(count == #Harness.names)
end

local function worn(changes)
    local look = Look.neutral()
    look.outfit, look.top, look.harness = 8, 5, 2
    for key, value in pairs(changes) do look[key] = value end
    return Harness.worn(look), look
end

-- A chest without any garment carries no harness. "Ohne BH" counts as bare.
assert(worn({}) and worn({top = 1, bra = 2}) and worn({top = 1, dress = 5}) and worn({top = 1, vest = 2}))
for _, look in ipairs({{harness = 1}, {top = 1, bra = 1}, {top = 1, bra = 17}, {duty = "police"}, {studio = true}}) do
    assert(not worn(look))
end

-- The straps rest on every layer above the skin. An open jacket presses knots flat, a closed coat hides all.
for body = 1, 2 do
    for cut = 2, #Harness.names do
        local pack = cut < 12 and "leather" or cut < 22 and "gothic" or "club"
        for _, layer in ipairs({false, "jacket"}) do
            local _, look = worn({body = body, harness = cut, harnessColor = 6, harnessMetal = 3, harnessFinish = 4})
            local parts = {{mesh = "body", kind = 1, key = "body"}, {mesh = "shirt", kind = 15, key = "a"},
                           {mesh = "legs", kind = 1}, {mesh = "belt", kind = 18, key = "b"}}
            local targets, part = {}, {}
            Harness.fit(look, function(name, file, kind, color, shape, library)
                assert(name == "harness" .. cut and file == Fabrics.texture and kind == 18)
                assert(color == Fabrics.palette[6] and shape == (layer and "jacket|" or "") .. "a|b")
                assert(library == rigs["assets/characters/harness-" .. pack .. "-" .. bodies[body] .. ".glb"])
                assert(targets.strapBed == beds[#beds])
                return part
            end, parts, targets, "top", layer or nil)
            local rest = beds[#beds]
            assert(rest.body == body and rest.covered == (layer == "jacket"))
            assert(table.concat(rest.layers, "|") == "shirt|legs|belt")
            assert(part.accent == Fabrics.palette[3] and part.variant == 304 and next(targets) == nil)
        end
    end
end
Harness.fit(select(2, worn({})), function() error("hidden harness") end, {}, {}, "coat")

-- The harness survives saving together with its leather, metal and finish.
local _, look = worn({harness = 31, harnessColor = 90, harnessMetal = 4, harnessFinish = 3})
local copy = Look.decode(Look.encode(look))
for _, key in ipairs({"harness", "harnessColor", "harnessMetal", "harnessFinish"}) do assert(copy[key] == look[key], key) end
print("PASS")
