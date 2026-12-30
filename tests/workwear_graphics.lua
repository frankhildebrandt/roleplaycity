local Clothing = require("games.linden.character.clothing")
local Editor = require("games.linden.editor")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1800, 1300, "Werkstatt und Kiez", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

local collections = {
    bottom = {{61, 27, 74}, {62, 48, 9}, {63, 91, 1}, {64, 29, 82}},
    shorts = {{4, 5, 81}, {5, 47, 1}, {6, 85, 2}},
    costume = {{20, 54, 1}, {21, 30, 1}, {22, 82, 1}, {23, 23, 1}},
}

-- Keep the same cut in each column and show a different rig in each row.
local function outfit(body, slot, item)
    local look = Look.neutral()
    look.body, look.top, look.outfit, look.trousers = body, 11, 8, 8
    look.skin, look.hair, look.topColor = body + 1, body == 1 and 3 or 2, 2
    look.socks, look.shoeCut, look.shoeColor, look.shoeAccent = 4, 10, 3, 2
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = unpack(item)
    return look
end

-- Reuse the fitted mesh when dyeing it. Refit the same garment after reshaping the body.
local function check(look, slot)
    local function mesh(dye, pattern)
        look[slot .. "Color"], look[slot .. "Print"] = dye, pattern
        local _, parts = Wardrobe.fit(Look.decode(Look.encode(look)))
        local fitted
        for _, piece in ipairs(parts) do
            if piece.kind == 15 and piece.variant == pattern and piece.color == Fabrics.palette[dye] then
                assert(not fitted and piece.texture and not piece.transparent)
                fitted = piece.mesh
            end
        end
        return assert(fitted)
    end
    local first = mesh(128, 128)
    assert(mesh(127, 127) == first)
    look.hipWidth, look.thighSize = 9, 9
    assert(mesh(127, 127) ~= first)
end

-- Exercise the shop's real family filters, live thumbnails, preview and cancel path.
local editor = Editor.new({name = "Mika", hidden = true}, fonts)
local function preview(look, slot, section, selection, brand, cut)
    local code = Look.encode(look)
    editor:prepare(code)
    editor.mode = "tailor"
    editor:select(5, section)
    editor:browse(1)
    local picker = editor.picker
    picker:arrange("brands")
    for i, group in ipairs(picker.groups) do
        if group.brand == brand then picker:filter(i) end
    end
    assert(picker.groups[picker.group].brand == brand)
    picker:choose(selection)
    assert(picker.draft[slot] == cut)
    editor:render(renderer, 0)
    assert(window.screenshot("build/workwear-shop-" .. slot .. ".png"))
    window.finish()
    editor:cancel()
    assert(Look.encode(editor.draft) == code)
end

if arg[3] == "service" then return require("tests.service_graphics")(renderer, check, preview, fonts.bold) end

local function sheet(slot, name, pose)
    local items = collections[slot]
    Studio.sheet(renderer, "workwear-" .. slot .. "-" .. name, #items, 2, function(p, i)
        local body, column = math.ceil(i / #items), (i - 1) % #items + 1
        local look = outfit(body, slot, items[column])
        p.id, p.yaw = 1, 0.19
        local distance, focus = pose(p, look, column)
        p.state.look = Look.encode(look)
        local scale = body == 1 and 1 or 0.925
        return distance * scale, focus * scale, 0
    end, function(i, x, y, w, h)
        local cut = items[(i - 1) % #items + 1][1]
        overlay.rect(x - w/2, y + h/2 - 42, w, 42, 0, 0xe2233c43)
        Panel.label(fonts.bold, cut .. "  " .. Clothing.labels[slot][cut], x, y + h/2 - 22, 20, 0xfff9ee, w - 24, "center")
    end)
end

local looks = {
    bottom = {
        {top = 40, topColor = 65, headwear = 7, hatColor = 39, hair = 4, shoeCut = 5},
        {top = 52, topColor = 3, hair = 24, belt = 9, beltColor = 3, shoeCut = 18},
        {top = 17, topColor = 91, topMotif = 15, headwear = 20, hatColor = 3, hair = 18, shoeCut = 4},
        {top = 13, topColor = 29, eyewear = 19, headwear = 25, hatColor = 3, hair = 13, shoeCut = 39},
    },
    shorts = {
        {top = 26, topColor = 1, headwear = 21, hatColor = 14, hair = 5, shoeCut = 13},
        {top = 11, topColor = 47, bottom = 6, bottomColor = 23, headwear = 22, hatColor = 47, shoeCut = 4},
        {top = 45, topColor = 85, eyewear = 15, hair = 6},
    },
    costume = {
        {headwear = 3, hatColor = 30, gloves = 2, hair = 5, shoeCut = 12},
        {headwear = 18, hatColor = 53, hair = 13, shoeCut = 13},
        {hair = 6, gloves = 4, glovesColor = 18, shoeCut = 6},
        {eyewear = 16, frameColor = 62, hair = 3},
    },
}

for _, slot in ipairs({"bottom", "shorts", "costume"}) do
    for body = 1, 2 do
        for _, item in ipairs(collections[slot]) do check(outfit(body, slot, item), slot) end
    end
    local short = slot == "shorts"
    local distance, focus = short and 4.1 or 6.1, short and 0.785 or 0.57
    if slot == "costume" then distance, focus = 9.5, 0.86 end
    sheet(slot, "front", function() return distance, focus end)
    sheet(slot, "looks", function(p, look, i)
        p.yaw = (i % 2 == 0 and -1 or 1) * 0.32
        look.skin = i + 1
        for key, value in pairs(looks[slot][i]) do look[key] = value end
        return 9.9, 0.86
    end)
    if slot ~= "costume" then
        sheet(slot, "belt", function(_, look)
            look.belt, look.beltColor, look.buckleColor = 2, 39, 62
            if short then look.bottom = 5 end
            return 3.2, 0.884
        end)
    end
    sheet(slot, "back", function(p, look)
        p.yaw, look.build, look.fitness = 3.42, 9, 1
        look.hipWidth, look.glutes = 9, 9
        return distance, focus
    end)
    sheet(slot, "run", function(p, look, i)
        p.yaw, p.speed, p.distance = -0.56, 5.8, i * 0.47
        look.build, look.fitness, look.thighSize = 1, 7, 1
        if short then look.bottom, look.bottomColor = i + 4, 3 end
        if slot == "costume" then return 9.5, 0.84 end
        return 7.3, 0.69
    end)
    sheet(slot, "seat", function(p, look, i)
        p.state.sitting, p.yaw, p.center = true, 0.67, -0.03
        look.build, look.fitness, look.thighSize, look.hipWidth = 9, 7, 9, 9
        if short then look.bottom, look.bottomColor = 8 - i, 1 end
        if slot == "costume" then return 7.5, 0.63 end
        return 6.4, 0.53
    end)
end

sheet("costume", "detail", function(p, _, i)
    p.yaw = i == 3 and 0.35 or -0.23
    return 4.2, 1.26
end)

for _, slot in ipairs({"bottom", "costume"}) do
    sheet(slot, "hems", function(p, look, i)
        look.shoeCut = i == 2 and 13 or 18
        p.yaw = 0.52
        return 2.95, 0.20
    end)
end

for inner = 5, 7 do
    sheet("shorts", "over-" .. inner, function(p, look)
        look.bottom, look.bottomColor, look.bottomPrint = inner, 1, 2
        p.yaw = inner == 6 and 2.73 or 0.41
        return 6.1, 0.57
    end)
end

local function shop(slot, section, selection, brand)
    local item = collections[slot][selection]
    local look = outfit(2, slot, item)
    look[slot] = 1
    if slot == "shorts" then look.bottom, look.bottomColor = 5, 1 end
    preview(look, slot, section, selection, brand, item[1])
end

shop("bottom", 10, 2, "Gassenlot")
shop("shorts", 20, 1, "Halbflut")
shop("costume", 16, 2, "Werksiel")

assert(not window.visible())
print("PASS workwear graphics | 11 cuts, both rigs, dye and fit cache, layers, motion and three shop previews")
