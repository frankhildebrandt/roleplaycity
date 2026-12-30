-- Exercise both rigs in the actual character renderer and the shop's garment picker.
local Editor = require("games.linden.editor")
local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Style = require("games.linden.editor.style")
local Torso = require("games.linden.character.torso")

local pages = {
    shirts = {
        {top = 65, topColor = 1, topPrint = 81},
        {top = 66, topColor = 83, belt = 25, beltColor = 30, bottom = 63},
        {top = 67, topColor = 82, shorts = 5, shortsColor = 30},
    },
    field = {
        {coat = 114, coatColor = 60, top = 67, topColor = 1},
        {coat = 115, coatColor = 46, top = 67, topColor = 30, bottom = 61, belt = 22, beltColor = 6},
        {coat = 119, coatColor = 85, top = 64, topColor = 2},
    },
    street = {
        {coat = 116, coatColor = 48, vest = 5, vestColor = 2, shorts = 5, shortsColor = 48},
        {coat = 117, coatColor = 7, coatPrint = 82, top = 20, topColor = 30},
        {coat = 118, coatColor = 3, top = 57, topColor = 47},
    },
    suits = {
        {costume = 25, costumeColor = 2},
        {dress = 57, dressColor = 77},
        {dress = 58, dressColor = 2},
    },
}

local function wear(p, body, outfit, view, full)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers, look.shoes = body, 3, 8, 3, 3
    for key, value in pairs(outfit) do look[key] = value end
    p.yaw = view == "back" and math.pi - 0.08 or 0.08
    if view == "seat" then p.state.sitting, p.yaw = true, 0.71 end
    if view == "run" or view == "broad" then
        local broad = view == "broad"
        for _, field in ipairs(Torso.fields) do look[field[1]] = broad and field[2] or 1 end
        look.build, look.fitness, look.height = broad and 9 or 1, broad and 7 or 1, broad and 9 or 1
        p.lead, p.speed, p.yaw = 28 + p.id % 3 * 6, broad and 2.4 or 4.9, broad and 0.41 or -0.56
    end
    if (view == "closed" or view == "broad") and Outfit.fastening(look) then look.coatClosure = 2 end
    p.id, p.state.look = 1, Look.encode(look)
    local saved = Look.decode(p.state.look)
    for key, value in pairs(outfit) do assert(saved[key] == value, key) end
    assert(Look.encode(saved) == p.state.look and saved.coatClosure == look.coatClosure)
    local scale = Stature.scale(body, look.height)
    local target = full and (body == 1 and 0.914 or 0.839) or (body == 1 and 1.21 or 1.11)
    if p.state.sitting then target = target - Stature.seatDrop(body, scale) + (full and 0.13 or 0) end
    return (full and 8.44 or 4.52) * scale, target * scale, 0
end

-- Keep the source outfit intact while trying every cut, including the permanently open robe.
local function fittingRoom(renderer, body)
    local editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.coatColor, look.topColor = body, 8, 3, 48, 83
    look.dressColor, look.costumeColor = 15, 2
    local total = 0
    for _, section in ipairs({8, 9, 11, 16}) do
        local slot = Style[section][1][1]
        look.top = slot == "coat" and 66 or 1
        local code = Look.encode(look)
        editor:prepare(code)
        editor.mode = "tailor"
        editor:select(5, section)
        editor:browse(1)
        local picker = editor.picker
        picker:arrange("brands")
        for i, group in ipairs(picker.groups) do
            if group.brand == "Kaimasche" then picker:filter(i) end
        end
        assert(picker.groups[picker.group].brand == "Kaimasche")
        for index, cut in ipairs(picker.ids) do
            picker:choose(index)
            editor:render(renderer, 0)
            assert(picker.draft[slot] == cut and picker.tiles[cut])
            assert(window.screenshot("build/revier-shop-" .. body .. "-" .. slot .. cut .. ".png"))
            window.finish()
            total = total + 1
        end
        editor:cancel()
        assert(Look.encode(editor.draft) == code)
    end
    assert(total == 12)
end

-- Clear the flared skirts when standing, preserving the seated pose of a plain garment.
local function freeHands(body)
    local function span(slot, cut, sitting)
        local look = Look.neutral()
        look.body, look[slot], look.outfit = body, cut, 8
        local actor = Figure.new(body, {sitting = sitting}, nil, 5, nil, look):run(0.5)
        return actor:distance("middle_03_l", "middle_03_r")
    end
    local function check(slot, cut, plain, extra)
        assert(span(slot, cut, false) > span(slot, plain, false) + extra)
        assert(math.abs(span(slot, cut, true) - span(slot, plain, true)) < 0.001)
    end
    check("coat", 116, 1, 0.075)
    check("dress", 57, 2, 0.085)
    check("dress", 58, 2, 0.040)
end

return function(renderer)
    for _, name in ipairs({"shirts", "field", "street", "suits"}) do
        for _, view in ipairs({"front", "back", "run", "broad", "seat", "closed"}) do
            if view ~= "closed" or name == "field" or name == "street" then
                Studio.sheet(renderer, "revier-" .. name .. "-" .. view, 3, 2, function(p, i)
                    local outfit = pages[name][(i - 1) % 3 + 1]
                    return wear(p, i <= 3 and 1 or 2, outfit, view, name == "suits" or outfit.coat == 116)
                end)
            end
        end
    end
    Studio.sheet(renderer, "revier-robe-seat", 4, 2, function(p, i)
        local body, cut = i <= 4 and 1 or 2, ({12, 34, 55, 63})[(i - 1) % 4 + 1]
        local outfit = {coat = 116, coatColor = 48, vest = 5, vestColor = 2, bottom = cut, bottomColor = 85}
        local _, target = wear(p, body, outfit, "seat")
        p.yaw, p.center = 0.9, -0.140
        return 2.45, target - 0.135, 0
    end)
    for body = 1, 2 do
        freeHands(body)
        fittingRoom(renderer, body)
    end
    assert(not window.visible())
    print("PASS Kaimasche | both rigs, 24 shop previews, closures, stride, free hands and seated lap")
end
