local Beards = require("games.linden.character.beard_catalog")
local Hair = require("games.linden.character.hair_catalog")
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Dressing = require("games.linden.editor.dressing")
local Studio = require("tests.studio")

-- Return the ids of all entries that bring their own mesh.
local function drawn(catalogue)
    local ids = {}
    for id, cut in ipairs(catalogue.cuts) do
        if cut.pack then ids[#ids + 1] = id end
    end
    return ids
end

-- Every solid surface must be followed by the soft edges of the same mesh.
local function edges(parts, count)
    local pairs = 0
    for i, part in ipairs(parts) do
        if part.kind == 2 then
            local edge = parts[i + 1]
            assert(edge.kind == 8 and edge.transparent and edge.mesh == part.mesh and edge.texture == part.texture)
            pairs = pairs + 1
        end
    end
    assert(pairs == count)
end

local sheets = {
    {name = "Salon", catalogue = Hair, angles = {0.36, -2.05}, zoom = function(id) return Hair.cuts[id][2] == 3 and 1.21 or 1 end},
    {name = "Bart", catalogue = Beards, angles = {0.36, -1.35}, zoom = function() return 0.62 end, hair = 13},
}

-- Check the rigid roots, deformable ends and tinted edge pass of every cut on many different heads.
return function(renderer)
    window.limit(0)
    window.resize(1190, 980)
    for _, sheet in ipairs(sheets) do
        local ids = drawn(sheet.catalogue)
        for body = 1, 2 do
            for section = 1, math.ceil(#ids / 20) do
                for view, angle in ipairs(sheet.angles) do
                    local name = ("%s-%d-%d-%d"):format(sheet.name, body, section, view)
                    Studio.sheet(renderer, name, 5, 4, function(p, i)
                        local id = ids[(i + 20 * (section - 1) - 1) % #ids + 1]
                        local look = Look.neutral()
                        look.body, look.hair = body, sheet.hair or 1
                        Dressing.set(look, sheet.catalogue.field, id)
                        look.profile, look.age = (i - 1) % 3 + 1, i % 3 + 1
                        look.color, look.skin = i % 6 + 2, (i + 1) % 6 + 1
                        look.glasses = i % 4 == 0 and 4 or 1
                        look.shape = (i - 1) % 9 + 1
                        local _, parts = Wardrobe.fit(look)
                        edges(parts, sheet.hair and 2 or 1)
                        p.state.look, p.yaw = Look.encode(look), angle
                        local distance, target = Studio.portrait(p, look, 4)
                        return distance * sheet.zoom(id), target
                    end)
                    print(name)
                    collectgarbage("collect")
                end
            end
        end
    end
end
