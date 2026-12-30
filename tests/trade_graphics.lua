-- Compare the same fitted cuts on both rigs in the hidden studio, including the extremes of every slider.
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Style = require("games.linden.editor.style")
local Torso = require("games.linden.character.torso")

local pages = {
    jackets = {
        {coat = 111, coatColor = 25, coatPrint = 82, vest = 12, vestColor = 30},
        {coat = 112, coatColor = 2, top = 63, topColor = 56, topPrint = 81},
        {coat = 113, coatColor = 40, coatPrint = 87, top = 64, topColor = 32},
    },
    shirts = {
        {top = 63, topColor = 56, topPrint = 81},
        {top = 64, topColor = 27, topPrint = 74},
        {coat = 113, coatColor = 40, coatPrint = 87, coatClosure = 2,
            top = 64, topColor = 27, topPrint = 74, vest = 11, vestColor = 32},
    },
    jersey = {
        {vest = 11, vestColor = 32},
        {vest = 12, vestColor = 30},
        {vest = 12, vestColor = 25, coat = 113, coatColor = 6, coatPrint = 87},
    },
    suits = {
        {costume = 24, costumeColor = 27, costumePrint = 82},
        {dress = 56, dressColor = 56},
        {dress = 56, dressColor = 25, dressPrint = 8},
    },
}

-- Share the complete walk-up, joint animation, saved IDs and cloth renderer used in play.
local function fit(p, body, outfit, view, full)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers, look.lower, look.shoes = body, 3, 8, 3, 3, 3
    for key, value in pairs(outfit) do look[key] = value end
    if view == "max" or view == "slim" or view == "seat" then
        local large = view ~= "slim"
        for _, field in ipairs(Torso.fields) do look[field[1]] = large and field[2] or 1 end
        look.build, look.fitness, look.height = large and 9 or 1, large and 7 or 1, large and 9 or 1
    end
    if view == "back" then p.yaw = math.pi - 0.1
    elseif view == "seat" then p.state.sitting, p.yaw = true, 0.69
    elseif view == "slim" then p.yaw, p.lead, p.speed = -0.57, 26 + p.id % 3 * 7, 4.9
    elseif view == "max" then p.yaw, p.lead, p.speed = 0.34, 30 + p.id % 3 * 5, 2.4
    else p.yaw = 0.06 end
    p.id, p.state.look = 1, Look.encode(look)
    local saved = Look.decode(p.state.look)
    for key, value in pairs(outfit) do assert(saved[key] == value, key) end
    local scale = Stature.scale(body, look.height)
    local target = full and (body == 1 and 0.914 or 0.839) or (body == 1 and 1.215 or 1.115)
    if p.state.sitting then target = target - Stature.seatDrop(body, scale) + (full and 0.130 or 0) end
    return (full and 8.45 or 4.22) * scale, target * scale, 0
end

-- Render the actual shop tiles for every cut. Cancelling each page must restore the same look.
local function fittingRoom(renderer)
    local editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.coatColor, look.topColor = 2, 8, 3, 25, 27
    look.dressColor, look.costumeColor, look.vestColor = 56, 27, 30
    local total = 0
    for _, section in ipairs({8, 9, 11, 16, 21}) do
        local slot = Style[section][1][1]
        look.top = slot == "coat" and 64 or 1
        local code = Look.encode(look)
        editor:prepare(code)
        editor.mode = "tailor"
        editor:select(5, section)
        editor:browse(1)
        local picker = editor.picker
        picker:arrange("brands")
        for i, group in ipairs(picker.groups) do
            if group.brand == "Faltensteg" then picker:filter(i) end
        end
        assert(picker.groups[picker.group].brand == "Faltensteg")
        for index, cut in ipairs(picker.ids) do
            picker:choose(index)
            editor:render(renderer, 0)
            assert(picker.draft[slot] == cut and picker.tiles[cut])
            assert(window.screenshot("build/trade-shop-" .. slot .. cut .. ".png"))
            window.finish()
            total = total + 1
        end
        editor:cancel()
        assert(Look.encode(editor.draft) == code)
    end
    assert(total == 9)
end

return function(renderer)
    for _, view in ipairs({"front", "back", "max", "slim", "seat"}) do
        for _, name in ipairs({"jackets", "shirts", "jersey", "suits"}) do
            Studio.sheet(renderer, "trade-" .. name .. "-" .. view, 3, 2, function(p, i)
                return fit(p, i <= 3 and 1 or 2, pages[name][(i - 1) % 3 + 1], view, name == "suits")
            end)
        end
    end
    fittingRoom(renderer)
    require("tests.drape_pixels")(renderer, true)
    assert(not window.visible())
    print("PASS Faltensteg | both rigs, nine shop previews, layers, max, running and seated")
end
