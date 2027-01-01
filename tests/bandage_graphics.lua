local Look = require("games.linden.character.look")
local Templates = require("games.linden.editor.templates")
local Studio = require("tests.armwear_studio")

-- check3d verband. The bandage on bare skin, sleeves, coats and uniforms of both bodies, at rest and in motion.
return function()
    os.ensureDirectory("build")
    Studio.open()
    local function put(look, values)
        for key, value in pairs(values) do look[key] = value end
    end
    local bare = {outfit = 8, vest = 1, armwear = 1}
    local rows = {
        {"Ohne Ärmel", bare}, {"Langarm", {outfit = 1, vest = 1, armwear = 1}},
        {"Jacke", {outfit = 1, vest = 1, armwear = 1, jacket = 2}}, {"Mantel", {outfit = 1, vest = 1, armwear = 1, coat = 10}},
        {"Opernstulpe", {outfit = 8, vest = 1, armwear = 27, armEnd = 3}},
        {"Polizei", bare, duty = 2}, {"Klinik", bare, duty = 7},
        {"Kräftig", {outfit = 8, vest = 1, armwear = 1, build = 9, fitness = 7, armSize = 9}},
    }
    Studio.sheet("verband", 8, 2, function(look, view, i)
        local row = rows[(i - 1) % 8 + 1]
        put(look, row[2])
        look.body = i <= 8 and 1 or 2
        view.left, view.dressed, view.duty = true, true, row.duty
        return row[1]
    end)
    Studio.sheet("verband-bewegung", 8, 2, function(look, view, i)
        local code = Templates.codes[i + 1]
        put(look, Look.decode(code))
        view.left, view.dressed, view.distance = true, true, 5.2
        if i % 2 == 0 then view.frames = 42 else view.emote = 1 end
        return "Vorlage " .. i
    end)
    print("PASS verband")
end
