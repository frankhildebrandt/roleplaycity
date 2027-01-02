local Look = require("games.linden.character.look")
local Fabrics = require("games.linden.character.fabrics")
local Coats = require("games.linden.character.coats")
local Appearance = require("games.linden.duty.appearance")
local Tailoring = require("games.linden.character.tailoring")
local tailored = {coat = true, jacket = true, bottom = true}

-- Capture the weights before the next garment reuses the same target table.
local function rig(path)
    local function part(_, name, targets)
        return {hangs = function() end, hem = function() return name == "top2" and 0.07 or 0.2 end, name = name, path = path, back = targets.backEase, tuck = targets.underShirt,
                ankle = targets.tucked, glasses = targets.glasses, opening = targets.opening,
                foundation = targets.foundation, conformity = targets.conformity}
    end
    return {part = part, has = function() return false end, pose = function() return path end}
end

-- Keep the fake rigs, tattoo surfaces and all garment caches private to this test.
local function fixture()
    local function surface(path, body, ink)
        if type(path) == "table" then return setmetatable({mask = body}, {__index = path}) end
        if type(path) == "number" then return {body = path, ink = body, stencil = true} end
        return {path = path, body = body, ink = ink, patterns = function(self, atlas) self.atlas = atlas end}
    end
    local function lined(texture, layers)
        local mask = {}
        for _, layer in ipairs(layers) do
            if layer.cloth then mask[layer.name] = {dye = layer.dye, shape = layer.shape} end
        end
        return surface(texture, mask)
    end
    local bed = {new = function() return {add = function() end} end}
    local env = setmetatable({Rig = {new = rig}, StrapBed = bed, Surface = {new = surface, lined = lined}}, {__index = _G})
    local loaded = {["games.linden.character.look"] = Look}
    for _, slot in ipairs({"masks", "hats", "neck", "ears", "wrists", "rings"}) do
        loaded["games.linden.character.accessories." .. slot] = function(r) r[slot] = true end
    end
    function env.require(name)
        if not loaded[name] then
            local path = name:gsub("%.", "/") .. ".lua"
            loaded[name] = setfenv(assert(loadfile(path)), env)()
        end
        return loaded[name]
    end
    return env.require("games.linden.character.wardrobe"), env.require("games.linden.character.accessories.init"),
           env.require("games.linden.character.underwear")
end

local Wardrobe, Accessories, Underwear = fixture()
local count = 0

-- Check the complete set of visible pieces, including the absence of duplicate limbs.
local function fit(look, expected)
    local pose, parts = Wardrobe.fit(look, "ink")
    local body = look.body == 1 and "male" or "female"
    assert(pose == "assets/characters/" .. body .. ".glb")
    assert(parts[1].mesh.name == "skin" and parts[1].kind == 1)
    local worn, names, hosiery = {}, {}
    for i, part in ipairs(parts) do
        local name, kind = part.mesh.name, part.kind
        assert(part.mesh.path:match("[/-]" .. body .. "[%d-]*%.glb$"), name)
        if kind == 1 or kind == 16 or kind == 17 then
            assert(part.texture.ink == "ink" and part.texture.body == look.body and part.color == parts[1].color)
            assert((kind == 17) == (part.texture.stencil == true))
        elseif kind == 15 then
            local slot = name:match("^(%a+)%d+$")
            if slot == "openCoat" then slot = "coat" end
            if slot == "overShorts" then slot = "shorts" end
            assert(part.texture.path == "assets/characters/" .. Fabrics.texture and not part.texture.ink)
            if look.studio then
                assert(part.variant == 1 and part.color == Fabrics.palette[1])
            elseif name == "danceShorts" then
                assert(part.variant == 1 and part.color == parts[i - 1].color)
            elseif slot == "swimEdge" or slot == "costumeAccent" then
                assert(part.variant == 1 and part.color ~= parts[i - 1].color)
            else
                local pattern = tailored[slot] and Tailoring.cloth(look, slot) or look[slot .. "Print"] or 1
                assert(part.variant == pattern)
                assert(part.color == Fabrics.palette[look[slot .. "Color"] or 1])
            end
        end
        if kind == 16 then
            assert(part.variant < 0 and not part.transparent)
            if hosiery then
                assert(part.texture == hosiery.texture)
                assert(part.variant == hosiery.variant and part.accent == hosiery.accent)
            end
            hosiery = part
        end
        if i > 1 and (kind == 1 or kind == 4 or kind >= 14) then
            assert(not worn[name] and not part.transparent, name)
            names[#names + 1] = name
        end
        worn[name] = part
    end
    local actual = table.concat(names, " ")
    assert(actual == expected, actual .. " instead of " .. expected)
    count = count + 1
    return worn
end

-- Peel back the same outfit without clearing any covered choices in the saved look.
local function combinations(look)
    look.socks = 4
    look.outfit, look.trousers, look.jacket = 8, 8, 4
    look.costume, look.dress, look.coat, look.top = 12, 4, 6, 2
    look.bra, look.briefs, look.bottom, look.gloves = 3, 5, 2, 2
    look.stockings, look.stockingsColor, look.stockingsPrint, look.stockingsWeave = 11, 3, 7, 4
    look.topColor, look.topPrint, look.bottomColor, look.bottomPrint = 12, 9, 6, 11
    look.mask, look.glasses, look.hair, look.beard = 2, 3, 1, 5
    look.swim, look.swimColor, look.swimPrint = 8, 2, 5
    local worn = fit(look, "swim8 swimEdge8 swimTrim8 swimLegs8 footwear ankles gloves")
    assert(worn.reader and worn.swimLegs8.kind == 16 and worn.swimTrim8.kind == 1)
    local renderer = {}
    Accessories.draw(renderer, {}, look)
    assert(renderer.masks and look.costume == 12)
    look.swim, renderer.masks = 1, nil
    worn = fit(look, "costume12 costumeAccent12 costumeTrim12 costumeLegs12 footwear ankles gloves")
    assert(not worn.reader and worn.parted and worn.costumeLegs12.kind == 16)
    assert(worn.goatee)
    Accessories.draw(renderer, {}, look)
    assert(not renderer.masks and look.glasses == 3 and look.mask == 2)
    look.costume = 1
    Accessories.draw(renderer, {}, look)
    worn = fit(look, "dress4 danceShorts dressTrim4 dressLegs footwear ankles gloves openCoat6")
    assert(renderer.masks and worn.reader and worn.parted and not worn.goatee)
    assert(worn.dressLegs.kind == 16 and worn.dressTrim4.kind == 1)
    look.hair = 8
    local collar = Wardrobe.collar(look)
    look.dress = 1
    assert(Wardrobe.collar(look) == collar)
    worn = fit(look, "top2 topTrim2 bra3 bottom2 bottomLegs2 footwear ankles gloves briefs5 openCoat6")
    assert(worn.bottom2.mesh.back == 1 and worn.bottom2.mesh.tuck == 0)
    assert(worn.bottomLegs2.kind == 16 and worn.ankles.mesh.ankle == 0)
    look.coat, look.gloves = 1, 1
    fit(look, "top2 topTrim2 bra3 bottom2 bottomLegs2 footwear ankles briefs5 jacket4")
    look.jacket = 1
    worn = fit(look, "top2 topTrim2 bra3 bottom2 bottomLegs2 footwear ankles briefs5")
    assert(worn.bottom2.mesh.back == 1 and worn.bottom2.mesh.tuck == 0 and worn.ankles.kind == 16)
    look.bottom, look.shoes = 5, 4
    worn = fit(look, "top2 topTrim2 bra3 bottom5 feet briefs5")
    assert(worn.feet.kind == 16 and worn.feet.mesh.ankle == 1)
    look.top = 1
    worn = fit(look, "bra3 torso3 arms waist bottom5 feet briefs5")
    assert(worn.waist.mesh.back == 1 and worn.bottom5.mesh.back == 1)
    look.bottom = 1
    worn = fit(look, "bra3 torso3 arms waist5 briefs5 legs5 feet")
    assert(worn.torso3.mesh.back == 0 and worn.briefs5.mesh.tuck == 0)
    assert(worn.legs5.kind == 16 and worn.feet.mesh.ankle == 0)
    look.top = 2
    worn = fit(look, "top2 topTrim2 bra3 waist5 briefs5 legs5 feet")
    assert(worn.briefs5.mesh.back == 1 and worn.briefs5.mesh.tuck == 0)
    look.coat = 6
    worn = fit(look, "top2 topTrim2 bra3 waist5 briefs5 legs5 feet openCoat6")
    assert(worn.briefs5.mesh.back == 1 and worn.briefs5.mesh.tuck == 0)
    look.coat = 4
    worn = fit(look, "waist5 briefs5 legs5 feet coat4 coatTrim4")
    assert(worn.briefs5.mesh.back == 0 and worn.briefs5.mesh.tuck == 1)
    look.coat, look.top, look.outfit = 1, 1, 1
    fit(look, "waist5 briefs5 legs5 trim1 upper1 feet")
    look.briefs = 1
    worn = fit(look, "trim1 upper1 shorts legs feet")
    assert(worn.legs.kind == 16 and worn.feet.kind == 16)
    look.shoes, look.trousers, look.bottom = 1, 1, 5
    fit(look, "bottom5 trim1 upper1 footwear ankles")
    look.bottom, look.top = 1, 2
    local waists = {"Jeans", "Denim", "Suit", "Denim", "Denim", "Denim", "Work", "Jeans"}
    for i, waist in ipairs(waists) do
        look.trousers = i > 7 and 1 or i
        fit(look, "top2 topTrim2_waist" .. waist .. " bra3 trousers" .. look.trousers .. " footwear ankles")
    end
    look.stockings = 1
    look.socks = 1
    fit(look, "top2 topTrim2_waistJeans bra3 trousers1 shoes03")
    look.top = 1
    fit(look, "trim1 male_casualsuit01 shoes03")
end

-- Only a visible neckline may shape the chest. Any closed garment above it hides both.
local function necklines(body)
    local look = Look.neutral()
    look.body, look.outfit, look.bottom = body, 8, 2
    look.swim, look.dress, look.coat, look.top, look.bra = 5, 23, 6, 22, 15
    local function check(opening, garment, legs, coat)
        local worn = fit(look, garment .. " " .. (legs or "bottom2 bottomLegs2") .. " footwear anklesSock" .. (coat or ""))
        for name in garment:gmatch("%S+") do
            local expected = body == 2 and name == "bra15" and 1 or opening
            assert(worn[name].mesh.opening == expected, name)
        end
    end
    check(1, "swim5 swimEdge5 swimTrim5", "swimLegs5")
    look.swim = 1
    check(0.107, "dress23 danceShorts dressTrim23", "dressLegs", " openCoat6")
    look.dress = 1
    check(0.112, "top22 topTrim22 bra15", nil, " openCoat6")
    look.coat = 4
    check(nil, "bottom2", "bottomLegs2", " coat4 coatTrim4")
    look.coat = 1
    check(0.112, "top22 topTrim22 bra15")
    look.top = 20
    check(nil, "top20 topTrim20 bra15")
    look.top = 1
    check(1, "bra15 torso15 arms waist")
    look.bra = 3
    check(nil, "bra3 torso3 arms waist")
end

-- The studio overrides a uniform as well as a private outfit and never edits either.
local function studio(look)
    local duty = Appearance.dress(look, 1)
    duty.swim, duty.costume, duty.bottom, duty.stockings = 8, 18, 2, 3
    assert(fit(duty, "trim1 duty1 dutyTrousers shoes03").reader)
    duty.studio, duty.bra, duty.briefs, duty.braColor, duty.briefsPrint = true, 3, 7, 6, 8
    local expected = "torso17 arms waist5 briefs5 legs5 feet"
    local worn = fit(duty, expected)
    assert(worn.feet.kind == 1 and worn.feet.mesh.ankle == 0 and worn.legs5.kind == 1)
    assert(worn.torso17.kind == 17 and worn.arms.kind == 17 and worn.waist5.kind == 17)
    assert(duty.bra == 3 and duty.briefs == 7 and duty.braColor == 6 and duty.briefsPrint == 8)
    look.studio, look.swim, look.gloves = true, 8, 4
    local cover = fit(look, expected)
    look.studio = nil
    fit(look, "swim8 swimEdge8 swimTrim8 swimLegs8 footwear anklesSock gloves")
    look.swim, look.gloves, look.shoes, look.socks = 1, 1, 4, 4
    look.outfit, look.trousers, look.bra, look.briefs = 8, 8, 17, 5
    look.braColor, look.braPrint, look.briefsColor, look.briefsPrint = 12, 4, 16, 7
    local chosen = fit(look, "torsoBare arms waist5 briefs5 legs5 feet")
    assert(chosen.torsoBare.mesh ~= cover.torso17.mesh and chosen.briefs5.mesh ~= cover.briefs5.mesh)
    -- Outside the studio default mode uses torsoBare on both rigs, with a minimal bandeau on body 2.
    assert(chosen.torsoBare.kind == 1 and chosen.arms.kind == 1 and chosen.waist5.kind == 1)
    assert((chosen.torsoBare.variant < 0 and -chosen.torsoBare.variant % 2^20 == 128) == (look.body == 2))
    look.picking = true
    local pick = fit(look, expected)
    assert(pick.torso17.mesh == cover.torso17.mesh and pick.briefs5.mesh == cover.briefs5.mesh)
    look.picking = nil
    look.briefs = 1
    worn = fit(look, "torsoBare arms waistShorts shorts legs feet")
    assert(worn.waistShorts.kind == 1 and worn.waistShorts.mesh.back == 1)
    Underwear.bareMode = 1
    worn = fit(look, "torsoBare arms waistShorts shorts legs feet")
    assert(worn.torsoBare.kind == 17 and worn.arms.kind == 17 and worn.waistShorts.kind == 17)
    Underwear.bareMode = 3
    worn = fit(look, "torsoBare arms waistShorts shorts legs feet")
    assert(worn.torsoBare.kind == 1 and worn.torsoBare.variant >= 0 and worn.arms.kind == 1 and worn.waistShorts.kind == 1)
    Underwear.bareMode = 2
end

-- Only the mascot is visible. The saved outfit returns when the wearer changes.
local function animals(look)
    look.hat, look.earL, look.wristR, look.ringL1, look.neck = 2, 3, 2, 2, 2
    look.dress, look.shoes, look.socks, look.gloves, look.stockings = 4, 3, 2, 3, 12
    look.costumeColor, look.costumePrint = 12, 4
    for cut = 17, 19 do
        look.costume = cut
        local saved = {}
        for key, value in pairs(look) do saved[key] = value end
        local pose, parts = Wardrobe.fit(look, "ink")
        assert(pose and #parts > 0)
        for _, part in ipairs(parts) do
            assert(part.kind == 15 and not part.transparent and not part.texture.ink)
        end
        count = count + 1
        local renderer = {}
        Accessories.draw(renderer, pose, look)
        Accessories.draw(renderer, pose, look, 14)
        assert(not next(renderer))
        for key, value in pairs(saved) do assert(look[key] == value, key) end
        look.hat = 1
        assert(not Wardrobe.collar(look))
        look.hat, look.swim = 2, 8
        local worn = fit(look, "swim8 swimEdge8 swimTrim8 swimLegs8 footwear anklesSock gloves")
        assert(worn.reader and worn.tucked and worn.anklesSock.kind == 14)
        Accessories.draw(renderer, pose, look)
        assert(renderer.masks and renderer.hats and renderer.neck)
        assert(renderer.ears and renderer.wrists and renderer.rings)
        look.swim = 1
    end
    look.costume = 1
    assert(fit(look, "dress4 danceShorts dressTrim4 dressLegs footwear anklesSock gloves").reader)
end

-- Older profiles have no fabric fields. A partial selection still gets the first dye and print.
local function defaults(body)
    local look = Look.neutral()
    look.body = body
    for _, key in ipairs({"bra", "briefs", "stockings", "dress", "top", "coat", "bottom", "costume", "swim"}) do
        look[key], look[key .. "Color"], look[key .. "Print"] = nil, nil, nil
    end
    look.stockingsWeave = nil
    fit(look, "trim1 male_casualsuit01 shoes03")
    for _, key in ipairs({"swim", "costume", "dress", "bottom", "coat", "top"}) do
        look[key] = Look.limits[key] + 1
    end
    fit(look, "trim1 male_casualsuit01 shoes03")
    look.swim, look.costume, look.dress, look.coat = nil, nil, nil, nil
    look.bottom, look.top, look.stockings, look.socks = 2, 2, 3, 4
    local worn = fit(look, "top2 topTrim2 bottom2 bottomLegs2 footwear ankles")
    assert(worn.ankles.accent == Fabrics.palette[1] and worn.bottom2.mesh.back == 1)
    look.coat = 9
    local angle = Coats.collar(look)
    for _, hair in ipairs({6, 7, 8, 49}) do
        look.hair = hair
        local adjusted = Wardrobe.collar(look)
        assert(adjusted > 0 and adjusted < angle)
        look.coat = 1
        assert(Wardrobe.collar(look) < adjusted)
        look.coat = 9
    end
    look.hat = 2
    assert(not Wardrobe.collar(look))
end

-- The same pair should keep its dyes while the hem, socks and bare ankle change.
local function shoes(body)
    local look = Look.neutral()
    look.body, look.shoes, look.socks = body, 4, 4
    look.shoeColor, look.shoeAccent = 11, 6
    local standard = "trim1 male_casualsuit01 "
    look.stockings = 27
    local knit = fit(look, standard .. "stockingFeet27").stockingFeet27
    assert(knit.kind == 16 and knit.mesh.ankle == 1)
    look.bottom, look.top = 2, 2
    knit = fit(look, "top2 topTrim2 bottom2 bottomLegs2 stockingFeet27").stockingFeet27
    assert(knit.kind == 16 and knit.mesh.ankle == 0)
    look.socks = 2
    assert(fit(look, "top2 topTrim2 bottom2 bottomLegs2 feetSock").feetSock.kind == 14)
    for cut = 2, Look.limits.shoeCut do
        local pair = "shoe" .. cut
        local foot = cut >= 21 and "shoeFeet" .. cut or cut >= 12 and "shoeShins" or "shoeAnkles"
        local expected = pair .. " " .. foot
        look.shoeCut, look.socks, look.stockings, look.bottom, look.top = cut, 4, 1, 1, 1
        local worn = fit(look, standard .. expected)
        assert(worn[pair].kind == 18 and worn[pair].variant == cut)
        assert(worn[pair].accent == Fabrics.palette[6] and worn[pair].color == Fabrics.palette[11])
        assert(worn[pair].mesh.ankle == 1 and worn[foot].kind == 1)
        look.socks = 2
        worn = fit(look, standard .. expected .. "Sock")
        assert(worn[foot .. "Sock"].kind == 14)
        look.bottom, look.top, look.stockings = 2, 2, 3
        worn = fit(look, "top2 topTrim2 bottom2 bottomLegs2 " .. expected .. "Sock")
        assert(worn[foot .. "Sock"].kind == 14 and worn.bottomLegs2.kind == 16)
        look.socks = 4
        worn = fit(look, "top2 topTrim2 bottom2 bottomLegs2 " .. expected)
        assert(worn[pair].mesh.ankle == 0 and worn[foot].kind == 16 and worn.bottomLegs2.kind == 16)
    end
end

-- A fitted liner supplies the skin below the shorts unless its own hem is completely hidden.
local function workwear(body)
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.top = body, 8, 8, 5
    look.socks, look.shoes, look.gloves = 4, 2, 2
    look.bottomColor, look.bottomPrint = 12, 8
    look.shortsColor, look.shortsPrint = 128, 128
    for short = 4, 8 do
        look.shorts = short
        for _, lining in ipairs({1, 5, 6, 7}) do
            look.bottom = lining
            local bare = lining == 1 or (short == 5 and lining == 7)
            local legs = bare and "overShortsLegs" .. short or "bottom" .. lining
            if not bare and lining ~= 5 then legs = legs .. " bottomLegs" .. lining end
            local worn = fit(look, "top5 topTrim5 overShorts" .. short .. " " .. legs .. " footwear ankles gloves")
            assert(worn.ankles.mesh.ankle == (lining == 5 and 1 or 0))
        end
    end
    look.costumeColor, look.costumePrint = 128, 128
    for cut = 20, 24 do
        look.costume = cut
        local expected = ("costume%d costumeAccent%d costumeTrim%d footwear ankles gloves"):format(cut, cut, cut)
        assert(fit(look, expected).ankles.mesh.ankle == 1)
    end
end

-- Let the outer cut own the exposed arms while preserving all covered choices on disk.
local function trade(body)
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.bottom = body, 8, 8, 5
    look.socks, look.shoes, look.gloves = 4, 2, 2
    local boots = " footwear ankles gloves"
    for vest = 11, 12 do
        look.vest, look.top, look.coat = vest, 1, 1
        local label = "vest" .. vest
        local alone = fit(look, label .. " vestTrim" .. vest .. " bottom5" .. boots)
        assert(alone[label].mesh.tuck == 0)
        for top = 63, 64 do
            look.top, look.coat = top, 113
            local layered = ("top%d topTrim%d %s bottom5%s openCoat113"):format(top, top, label, boots)
            assert(fit(look, layered)[label].mesh.tuck == 1)
            for coat = 111, 112 do
                look.coat = coat
                fit(look, ("bottom5%s coat%d coatTrim%d"):format(boots, coat, coat))
                look = Look.decode(Look.encode(look))
                assert(look.top == top and look.vest == vest and look.coat == coat)
            end
        end
    end
    local apron = "dress56 danceShorts dressTrim56 dressLegs"
    look.dress, look.coat = 56, 112
    fit(look, apron .. boots)
    look.coat = 113
    fit(look, apron .. boots .. " openCoat113")
    look.costume = 24
    fit(look, "costume24 costumeAccent24 costumeTrim24" .. boots)
    look.costume, look.coat = 1, 1
    fit(look, apron .. boots)
    for _, cut in ipairs({20, 49}) do
        local dress = ("dress%d danceShorts dressTrim%d dressLegs"):format(cut, cut)
        look.dress, look.coat = cut, 1
        fit(look, dress .. " dressOrnament" .. cut .. boots)
        for _, coat in ipairs({6, 163}) do
            look.coat = coat
            fit(look, dress .. boots .. " openCoat" .. coat)
        end
    end
end

for body = 1, 2 do
    workwear(body)
    trade(body)
    shoes(body)
    defaults(body)
    necklines(body)
    for build = 1, Look.limits.build do
        for fitness = 1, Look.limits.fitness do
            local look = Look.neutral()
            look.body, look.build, look.fitness = body, build, fitness
            combinations(look)
            studio(look)
            animals(look)
        end
    end
end
require("tests.wardrobe_materials")(Wardrobe)
require("tests.openwork")(Wardrobe)
print("PASS outfit layers | " .. count .. " fits on both rigs, waist, ankles, masks, tattoos, duty, studio and mascots")
