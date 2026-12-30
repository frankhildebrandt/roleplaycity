-- Use contrasting shirts to expose gaps and clipping at the waist, neck and cuffs.
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Style = require("games.linden.editor.style")
local Torso = require("games.linden.character.torso")

local wardrobe = {
    Spillholz = {{25, 20}, {30, 26}, {39, 40}, {27, 56}, {32, 10}},
    Pechdraht = {{39, 26}, {49, 20}, {22, 20}, {3, 57}, {42, 61}},
    Klangbeton = {{102, 53}, {98, 20}, {1, 60}, {23, 10}, {29, 39}},
    Kreidehaus = {{30, 61}, {4, 61}, {32, 39}, {2, 61}, {23, 61}, {9, 61}},
    Steinkamm = {{5, 40}, {28, 61}, {72, 26}, {54, 67}, {42, 40}},
}

local function pose(p, look, view)
    p.yaw = view == "back" and math.pi or 0.11
    if view == "seat" then p.yaw, p.state.sitting = 0.85, true end
    if view == "run" then p.yaw, p.speed, p.lead = -0.48, 4.9, 25 + p.id % 4 * 5 end
    if view == "broad" then
        for _, field in ipairs(Torso.fields) do look[field[1]] = field[2] end
        look.build, look.fitness = Look.limits.build, Look.limits.fitness
        p.yaw, p.speed, p.lead = 0.59, 2.4, 30
    end
    if (view == "closed" or view == "broad") and Outfit.fastening(look) then look.coatClosure = 2 end
    p.state.look = Look.encode(look)
    local restored = Look.decode(p.state.look)
    assert(restored.coat == look.coat and restored.coatClosure == look.coatClosure and restored.top == look.top)
    local target = look.body == 1 and 1.208 or 1.108
    if p.state.sitting then target = target - Stature.seatDrop(look.body, 1) end
    return 4.68, target, 0
end

local function sheets(renderer, group)
    local items = wardrobe[group.brand]
    assert(#items == #group.ids)
    Studio.resize(270 * #items, 810)
    for _, view in ipairs({"front", "back", "run", "seat", "closed", "broad"}) do
        Studio.sheet(renderer, "nordsteg-" .. group.ids[1] .. "-" .. view, #items, 2, function(p, i)
            local look = Look.neutral()
            local index = (i - 1) % #items + 1
            look.body, look.skin, look.outfit, look.trousers = i <= #items and 1 or 2, 3, 8, 3
            look.coat, look.coatColor, look.top = group.ids[index], unpack(items[index])
            look.topColor = (look.coatColor == 2 or look.coatColor == 32) and 30 or 2
            return pose(p, look, view)
        end)
    end
end

-- Render the actual brand filters and thumbnails. Cancelling must restore the incoming look.
local function fittingRoom(renderer, body)
    local editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.top, look.coatColor = body, 8, 3, 20, 30
    local code, count = Look.encode(look), 0
    editor:prepare(code)
    editor.mode = "tailor"
    for i, section in ipairs(Style) do
        if section[1][1] == "coat" then editor:select(5, i) end
    end
    editor:browse(1)
    local picker = editor.picker
    picker:arrange("brands")
    for i, group in ipairs(picker.groups) do
        if wardrobe[group.brand] then
            picker:filter(i)
            for index, cut in ipairs(picker.ids) do
                picker:choose(index)
                editor:render(renderer, 0)
                assert(picker.draft.coat == cut and picker.tiles[cut])
                window.finish()
                count = count + 1
            end
        end
    end
    editor:cancel()
    assert(count == 26 and Look.encode(editor.draft) == code)
end

return function(renderer)
    for _, group in ipairs(require("games.linden.brands.collections").coats.groups) do
        if wardrobe[group.brand] then sheets(renderer, group) end
    end
    Studio.resize(1200, 820)
    for body = 1, 2 do fittingRoom(renderer, body) end
    assert(not window.visible())
    print("PASS Nordsteg | 52 shop previews, front, back, stride, lap, fastenings and broad frame")
end
