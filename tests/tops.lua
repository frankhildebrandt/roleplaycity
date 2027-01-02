local Corvane = require("games.linden.character.corvane")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Torso = require("games.linden.character.torso")
local Dressing = require("games.linden.editor.dressing")
local rigs, count = {}, 0
local animated = {"blink1", "speech", "smile", "brow"}

-- A fit must use the requested rig and morphs even when a cached mesh changes colour.
local function rig(path)
    assert(not rigs[path])
    local function part(_, name, targets, animation)
        assert(animation == animated)
        return {name = name, shape = targets.shape, path = path, loose = targets.underShirt,
                coat = targets.outerSleeve, fold = targets.backEase}
    end
    rigs[path] = {part = part}
    return rigs[path]
end

local Tops = require("tests.tailoring_fixture")("tops", rig)
assert(#Tops.names == 280 and Tops.names[1] == "Ohne Top" and Tops.names[26] == "Arbeitsshirt")
assert(Look.limits.top == #Tops.names)
assert(#Fabrics.palette == #Fabrics.colors and #Fabrics.prints == 128)
local labels = {}
for _, label in ipairs(Tops.names) do
    assert(label ~= "" and not labels[label])
    labels[label] = true
end
for _, look in ipairs({{}, {top = 1}, {top = 0}, {top = #Tops.names + 1}}) do Tops.fit(look) end
assert(next(rigs) == nil)

local street = {[223] = "Biker", [224] = "Lace", [225] = "Race", [226] = "Hood",
                [227] = "Frill", [228] = "College", [229] = "Vinyl", [280] = "Rib"}
local function check(look, path)
    local shape = look.build .. look.fitness
    local style = street[look.top]
    local panel = style and "Street" .. style or look.top
    local targets = {shape = shape}
    local parts, texture, mesh
    local function lowerSkin() return texture end
    local function add(name, file, kind, color, fit, library)
        local trim = name == "streetLaceEyelets"
        assert((trim and look.top == 224 or name == "top" .. panel or look.top == 278 and name == "topCups278") and fit == shape and library == rigs[path])
        assert(targets.taut == Tops.taut[look.top])
        assert(targets.sculpted == (look.body == 2 and 1 or nil))
        assert(file == Fabrics.texture and kind == 15 and color == (trim and 0xf3bd59 or Fabrics.palette[look.topColor]))
        parts[#parts + 1] = {mesh = library:part(name, targets, animated)}
        return parts[#parts]
    end
    -- Material and size are independent. Cross the full palette on the reference shape of every cut.
    local reference = look.build == 5 and look.fitness == 4
    for dye = 1, reference and #Fabrics.colors or 16 do
        look.topColor, texture = dye, {}
        for pattern = 1, reference and #Fabrics.prints or 64 do
            look.topPrint = pattern
            parts = {{kind = 1, color = 0xe9c5af}, worn = {}}
            Tops.fit(look, add, parts, targets, animated, lowerSkin)
            local cloth, trim = parts[2], parts[#parts]
            assert(targets.opening == Tops.openings[look.top] and targets.taut == nil)
            local variant = pattern
            if style then variant = Fabrics.style(pattern, 33 + look.top - 223) end
            if look.top == 229 then variant = Fabrics.style(pattern, 46) + 32768*(look.body-1) end
            if look.top == 280 then variant = Fabrics.style(pattern, 51) + 32768*(look.body-1) end
            assert(#parts == ((look.top == 224 or look.top == 278) and 4 or 3) and cloth.variant == variant and not cloth.transparent)
            if look.top == 224 then assert(parts[3].variant == 1 and parts[3].mesh.name == "streetLaceEyelets") end
            assert(trim.texture == texture and trim.kind == 1 and trim.color == parts[1].color)
            assert(trim.variant == 0 and trim.transparent == false)
            assert(trim.mesh.name == "topTrim" .. panel and trim.mesh.path == path)
            assert(trim.mesh.shape == shape and (not mesh or trim.mesh == mesh))
            mesh = trim.mesh
            count = count + 1
        end
    end
end

-- Changing the old trousers must replace just the exposed waist and keep both torso sides in the key.
local function waistbands(body)
    local look = Look.neutral()
    look.body, look.height, look.build, look.fitness = body, 9, 1, 7
    look.top, look.outfit, look.chest, look.bust = 8, 8, 5, 7
    look.bustL, look.bustR, look.liftL, look.liftR = 1, 5, 5, 1
    local function fit(trousers, waist, bottom)
        look.trousers, look.bottom = trousers, bottom or 1
        local parts, targets = {{}, worn = {}}, {}
        Torso.bind(targets, look)
        local function add(name)
            local part = {name = name}
            parts[#parts + 1] = part
            return part
        end
        Tops.fit(look, add, parts, targets, animated, function() return true end)
        assert(not targets.underShirt and not targets.outerSleeve and not targets.backEase)
        local trim = parts[#parts].mesh
        if look.top == 278 then assert(parts[3].name == "topCups278") end
        assert(#parts == (look.top == 278 and 4 or 3) and trim.name == "topTrim" .. look.top .. (waist or ""))
        return trim
    end
    local jeans, shorts = fit(1, "_waistJeans"), fit(8, "_waistShorts")
    local denim = fit(2, "_waistDenim")
    for i = 4, 6 do assert(fit(i, "_waistDenim") == denim) end
    assert(fit(3, "_waistSuit") ~= denim and fit(7, "_waistWork") ~= denim)
    assert(fit(1, "_waistJeans") == jeans)
    local plain = fit(2, nil, 2)
    look.briefs = 5
    assert(fit(8) == plain)
    look.briefs = 1
    for _, key in ipairs(Torso.sides) do
        local value = look[key]
        look[key] = 3
        assert(fit(2, "_waistDenim") ~= denim)
        look[key] = value
        assert(fit(2, "_waistDenim") == denim and fit(8, "_waistShorts") == shorts)
    end
    for cut = 250, 269 do
        look.top = cut
        assert(Tops.openings[cut] == Torso.cups and not Tops.overWaist(look))
        assert(fit(1, "_waistJeans") ~= fit(2, "_waistDenim"))
    end
    for cut = 270, 279 do
        look.top = cut
        assert(Tops.overWaist(look) == (cut == 277))
        if cut == 277 then
            assert(fit(1) == fit(2))
        else
            assert(fit(1, "_waistJeans") ~= fit(2, "_waistDenim"))
            fit(3, "_waistSuit")
            fit(7, "_waistWork")
            fit(8, "_waistShorts")
        end
    end
    look.top = 20
    assert(fit(2) == fit(3))
    look.top = 84
    assert(Tops.tucked(look))
    local tucked = fit(2)
    look.vest = 9
    assert(not Tops.tucked(look))
    local loose = fit(2)
    assert(loose ~= tucked and loose.loose == 1 and not tucked.loose)
    look.vest = 13
    assert(Tops.tucked(look) and fit(2) == tucked)
    look.top, look.vest = 88, 17
    local sleeve = fit(2)
    look.coat = 117
    local folded = fit(2)
    assert(folded ~= sleeve and folded.fold == 1 and folded.coat == -1)
    look.vest = 13
    assert(fit(2) == folded)
    look.coat = 1
    assert(fit(2) == sleeve)
end

-- Selecting or removing a top in the editor must leave the other two layers intact.
local function layers(body, cut)
    for slot, under in pairs({bra = 4, swimTop = 2}) do
        local look = Look.neutral()
        look.body = body
        Dressing.set(look, slot, under)
        Dressing.set(look, "top", cut)
        Dressing.set(look, "jacket", 3)
        local saved = Look.decode(Look.encode(look))
        assert(saved[slot] == under and saved.top == cut and saved.jacket == 3)
        Dressing.set(saved, "top", 1)
        assert(saved[slot] == under and saved.top == 1 and saved.jacket == 3)
    end
end

local packs = {
    Business = "business", Abend = "evening", Club = "club", Street = "street", Alltag = "daily",
    Sport = "sport", Arbeit = "work", Retro = "retro", Sommer = "summer", Avantgarde = "avantgarde",
}
local klint = {}
for _, item in ipairs(require("games.linden.character.klint.tops")) do
    local cut = item[3].top
    assert(cut >= 123 and not klint[cut] and Tops.names[cut] == item[1])
    klint[cut] = "tops-klint-" .. assert(packs[item[2]])
end

for body, name in ipairs({"male", "female"}) do
    waistbands(body)
    local look = {body = body}
    for cut = 2, #Tops.names do
        look.top = cut
        local row = Corvane.cuts.top[cut]
        local library = row and row.pack or cut == 280 and "street-hearts" or cut >= 228 and "street-college" or cut >= 223 and "street-tops" or klint[cut] or cut == 26 and "separates" or cut >= 98 and "tops-corsets" or
                        cut > 67 and "tops-hansekontor" or cut > 64 and "tops-revier" or
                        cut > 62 and "tops-trade" or
                        cut > 54 and "tops-shift" or cut > 42 and "tops-night" or cut > 26 and "tops-mode" or "tops"
        local path = "assets/characters/" .. library .. "-" .. name .. ".glb"
        local saved = Look.neutral()
        saved.body, saved.top, saved.topMotif = body, cut, #Fabrics.motifs
        local code = Look.encode(saved)
        local restored = Look.decode(code)
        assert(restored.top == cut and restored.topMotif == saved.topMotif and Look.encode(restored) == code)
        if cut >= 27 then layers(body, cut) end
        for build = 1, Look.limits.build do
            for fitness = 1, Look.limits.fitness do
                look.build, look.fitness = build, fitness
                check(look, path)
            end
        end
    end
end
print("PASS tops | " .. count .. " fits, " .. #Tops.names-1 .. " cuts, cached waistbands, asymmetric fits and skin maps")
