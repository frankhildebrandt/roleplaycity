local Clothing = require("games.linden.character.clothing")
local Editor = require("games.linden.editor")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1280, 800, "Revierwechsel · Kantwasser und Rostblüte", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

local styles = {
    {"bottom", 65, 60, 1, 158}, {"bottom", 66, 54, 1, 159}, {"bottom", 67, 1, 2, 163},
    {"bottom", 68, 91, 1, 161}, {"bottom", 69, 32, 123, 158}, {"bottom", 70, 28, 1, 161},
    {"shorts", 9, 47, 1, 160}, {"skirt", 24, 47, 9, 163}, {"swimBottom", 15, 85, 1, 1},
}
local leather = {
    [158] = {42, 39}, [159] = {30, 52}, [160] = {47, 2}, [161] = {40, 46},
    [162] = {2, 37}, [163] = {3, 119}, [164] = {9, 43},
}
for cut = 158, 164 do styles[#styles + 1] = {"shoeCut", cut, nil, nil, cut} end

local function outfit(body, i)
    local slot, cut, color, print, pair = unpack(styles[i], 1, 5)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers = body, body + 1, 8, 8
    look.top, look.topColor, look.lower, look.socks, look.shoes = 11, 2, 5, 4, 4
    if slot == "shoeCut" then
        look.shorts, look.shortsColor = 9, 30
    else
        look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, color, print
    end
    look.shoeCut = pair
    if leather[pair] then look.shoeColor, look.shoeAccent = unpack(leather[pair]) end
    return look
end

-- Keep the physical uncoloured mesh across dye changes, but never across cuts or over a changed body.
local function fitting(body)
    local function mesh(look, slot, dye)
        look[slot .. "Color"], look[slot .. "Print"] = dye, dye
        local _, parts = Wardrobe.fit(Look.decode(Look.encode(look)))
        local variant = dye + (slot == "shorts" and Fabrics.finish.satin or 0)
        for _, piece in ipairs(parts) do
            if piece.kind == 15 and piece.variant == variant and piece.color == Fabrics.palette[dye] then
                assert(piece.texture and not piece.transparent)
                return piece.mesh
            end
        end
        error("Missing " .. slot)
    end
    for i = 1, 9 do
        local slot = styles[i][1]
        local look = outfit(body, i)
        local first = mesh(look, slot, 128)
        assert(mesh(look, slot, 127) == first)
        look.hipWidth, look.thighSize = 9, 9
        assert(mesh(look, slot, 127) ~= first)
    end
    local suit = outfit(body, 9)
    local neoprene = mesh(suit, "swimBottom", 123)
    suit.swimBottom = 11
    assert(mesh(suit, "swimBottom", 123) ~= neoprene)
    suit.swimBottom = 15
    assert(mesh(suit, "swimBottom", 123) == neoprene)
end

local function caption(i, x, y, w, h)
    local slot, cut = unpack(styles[i])
    local brand = slot == "shoeCut" and "Rostblüte" or "Kantwasser"
    local title = cut .. "   " .. Clothing.labels[slot][cut]
    overlay.rect(x - w/2, y + h/2 - 54, w, 54, 0, 0xe2233c43)
    Panel.label(fonts.bold, brand, x, y + h/2 - 40, 14, 0xf3bf88, w - 24, "center")
    Panel.label(fonts.bold, title, x, y + h/2 - 19, 20, 0xfff9ee, w - 24, "center")
end

-- Keep the full hems visible and move in close for the low quarters and the two different heels.
local function sheet(name, body, setup)
    Studio.sheet(renderer, "kaje-" .. name, 4, 4, function(p, i)
        local look = outfit(body or (i + math.floor((i - 1) / 4)) % 2 + 1, i)
        local scale = look.body == 1 and 1 or 0.925
        local height, centre = 1.47, 0.50
        p.id, p.yaw, p.state.walk = 1, i == 7 and 0.83 or 0.34, 1
        if i >= 7 and i <= 9 then height, centre = 0.89, 0.76 end
        if i > 9 then
            local tall = look.shoeCut == 160 or look.shoeCut == 163
            height, centre = tall and 0.54 or 0.465, tall and 0.135 or 0.11
            p.yaw = look.shoeCut == 162 and 2.30 or 1.06
        end
        if setup then height, centre = setup(p, look, i, height, centre) end
        if i > 9 or p.state.sitting then
            local advance = p.state.sitting and 0.29 or 0.079
            p.center = -math.sin(p.yaw) * advance / (height * 4)
        end
        p.state.look = Look.encode(look)
        return 4 * height * scale / 0.462 + 0.09, centre * scale, 0
    end, caption)
end

local function reverse(p, look, i, height, centre)
    p.yaw, look.build, look.fitness = i > 9 and 0.65 or 3.64, 9, 1
    look.hipWidth, look.glutes, look.thighSize = 9, 9, 9
    return height, centre
end

local function stride(p, look, i)
    p.yaw, p.speed, p.lead = 1.21, 1.55, 76
    look.build, look.fitness = 1, 7
    if i == 7 then look.bottom, look.bottomColor = 5, 30 end
    if i > 9 then return 0.87, 0.26 end
    return 1.48, 0.50
end

local function seat(p, look, i)
    p.yaw, p.state.sitting, p.tilt = 0.65, true, math.rad(-16)
    look.build, look.fitness, look.thighSize, look.hipWidth = 9, 7, 9, 9
    if i > 9 then
        look.stockings, look.stockingsColor = 22, 3
        return 1.07, 0.09
    end
    return 1.36, 0.27
end

local function sprint(p, look, i)
    p.speed, p.lead, p.yaw = 7.6, 90, 0.43
    look.build, look.fitness, look.belly, look.glutes, look.calfSize = 9, 1, 9, 9, 9
    if i > 9 then look.bottom, look.shorts, look.bottomColor = 5, 1, 82 end
    return 1.55, 0.50
end

Studio.resize(1600, 1600)
sheet("catalogue")
for body = 1, 2 do
    fitting(body)
    sheet("front-" .. body, body)
    sheet("reverse-" .. body, body, reverse)
    sheet("stride-" .. body, body, stride)
    sheet("seat-" .. body, body, seat)
    sheet("sprint-" .. body, body, sprint)
    require("tests.kaje_pixels")(sheet, body)
end

-- Open a real shop thumbnail for each slot, then drop the preview without saving it.
Studio.resize(1600, 1050)
local editor = Editor.new({name = "Mika", hidden = true}, fonts)
for _, item in ipairs({{6, 10, 6}, {7, 20, 1}, {8, 22, 1}, {9, 18, 1}, {14, 4, 5}}) do
    local i, section, index = unpack(item)
    local slot, cut = unpack(styles[i])
    local code = Look.encode(outfit(i % 2 + 1, 1))
    editor:prepare(code)
    editor.mode = "tailor"
    editor:select(5, section)
    editor:browse(1)
    local picker = editor.picker
    picker:arrange("brands")
    for j, group in ipairs(picker.groups) do
        if group.brand == (slot == "shoeCut" and "Rostblüte" or "Kantwasser") then picker:filter(j) end
    end
    picker:choose(index)
    assert(picker.draft[slot] == cut)
    editor:render(renderer, 0)
    assert(window.screenshot("build/kaje-shop-" .. slot .. ".png"))
    window.finish()
    editor:cancel()
    assert(Look.encode(editor.draft) == code)
end
assert(not window.visible())
print("PASS kaje | both rigs, fitting, cache, 176 studio views, 32 skin comparisons and five shop previews")
