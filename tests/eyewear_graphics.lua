local brands = require("games.linden.brands.optics")
local Eyewear = require("games.linden.character.accessories.eyewear")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local label = require("games.linden.ui.panel").label
local Studio = require("tests.studio")

local dyes = {
    62, 28, 30, 39, 9, 38, 92, 3, 14, 30, 27, 84, 48, 55, 98, 1,
    62, 3, 55, 1, 6, 3, 39, 49, 85, 3, 82, 1, 23, 9, 22, 47,
}
local styles = {
    38, 13, 61, 19, 3, 43, 22, 26, 42, 17, 66, 27, 62, 32, 46, 23,
    21, 64, 34, 49, 35, 11, 12, 45, 59, 2, 48, 9, 33, 40, 6, 55,
}

local function make(cut, second)
    local look = Look.neutral()
    local i = cut - 1
    look.eyewear, look.frameColor = cut, (dyes[i]-1) % #Fabrics.palette + 1
    look.glasses = i%4 + 1
    look.body = (i + math.floor((i-1)/4) + (second and 1 or 0)) % 2 + 1
    look.age, look.profile, look.shape = i%3 + 1, (i+1)%3 + 1, 3 + i%5
    look.skin, look.eyes = (i*5)%6 + 1, (i*3)%8 + 1
    look.hair, look.color = styles[i], (i*5)%7 + 1
    if look.body == 2 then look.lipstick, look.eyeliner = i%5 + 2, 3 end
    return look
end

local function pair(look)
    local _, parts = Wardrobe.fit(look)
    local frame, lens
    for _, part in ipairs(parts) do
        if part.kind == 9 then
            assert(not lens, "Overlapping frames")
            if frame then lens = part else frame = part end
        elseif part.kind == 8 then
            assert(not frame, "Draw hair tips before clear lenses")
        end
    end
    assert(frame and lens and frame.mesh and lens.mesh and frame.mesh ~= lens.mesh)
    assert(frame.texture and frame.texture == lens.texture)
    assert(frame.color == Fabrics.palette[look.frameColor] and lens.color == 0xffffff)
    assert(lens.variant == (look.eyewear < 18 and 1 or 0))
    return frame.mesh, lens.mesh
end

local function masked()
    local look = make(9, false)
    for _, costume in ipairs({12, 17}) do
        look.costume = costume
        local _, parts = Wardrobe.fit(look)
        for _, part in ipairs(parts) do assert(part.kind ~= 9) end
        assert(look.eyewear == 9)
    end
end

-- Keep the studio key light fixed and leave room for the name and sign below each portrait.
local function show(p, look, yaw)
    p.id, p.yaw, p.state.look = 1, yaw, Look.encode(look)
    p.center = -math.sin(yaw) * .087
    return 2.04, Stature.eyeHeight(look.body, false, look.height) - .014, 0
end

local function caption(fonts, marks, cut, cx, cy, w, h)
    local brand = marks[Eyewear.brand[cut]]
    local x, y = cx-w/2, cy+h/2-42
    overlay.rect(x, y, w, 42, 0, 0xf9f6ec)
    overlay.rect(x, y, w, 3, 0, brand.colors[2])
    brand.tile:draw(1, x+12, y+7, 30, 30, 0xffffff)
    label(fonts.bold, Eyewear.names[cut], x+53, y+22, 22, brand.colors[1], w-108)
    label(fonts.body, ("%02d"):format(cut), x+w-16, y+22, 18, brand.colors[1], 40, "right")
end

return function(renderer)
    assert(os.ensureDirectory("build"))
    local marks, fonts = {}, require("engine.client.fonts").new()
    for _, brand in ipairs(brands) do
        marks[brand.id] = {colors = brand.colors, tile = overlay.Tiles.new(brand.logo, 1, 1)}
    end
    window.resize(1600, 1536)
    window.limit(0)
    masked()
    for group, name in ipairs({"klar", "sonne"}) do
        local first = 2 + 16*(group-1)
        Studio.sheet(renderer, "brillen-" .. name, 4, 4, function(p, i)
            local look = make(first+i-1, false)
            local a, b = pair(look)
            local other = Look.decode(Look.encode(look))
            assert(other.eyewear == look.eyewear and other.frameColor == look.frameColor)
            other.frameColor = #Fabrics.palette
            local c, d = pair(other)
            assert(a == c and b == d, "Rebuilt eyewear on dye change")
            return show(p, look, ({-.12, .29, -.36, .12})[(i-1)%4+1])
        end, function(i, ...) caption(fonts, marks, first+i-1, ...) end)
        Studio.sheet(renderer, "brillen-sitz-" .. name, 4, 4, function(p, i)
            local look = make(first+i-1, true)
            local high = i%2 == 0
            look.nose, look.depth, look.bridge = 9, 7, 7
            look.noseLength, look.ears, look.shape = high and 1 or 7, high and 7 or 1, high and 1 or 9
            look.cheeks, look.bones, look.eyeSize = 9, 7, 5
            look.mask, look.hat = 2 + i%3, i%4 == 1 and 2 + math.floor(i/4)%3 or 1
            if i%4 == 0 then look.mask, look.hair = 1, 9 end
            pair(look)
            return show(p, look, ({.14, -.57, .81, -1.42})[(i-1)%4+1])
        end, function(i, ...) caption(fonts, marks, first+i-1, ...) end)
    end
    print("PASS eyewear | both heads, 32 cuts, frame dyes, hair, hats, masks and nose extremes")
end
