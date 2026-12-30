local Arms = require("tests.armwear_studio")
local Armwear = require("games.linden.character.armwear")
local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

local function wear(look, body, cut, color, dress)
    look.body, look.dress, look.dressColor = body, dress, color
    look.hair, look.skin, look.color = body == 1 and 2 or 66, 3, 2
    look.socks, look.shoeCut, look.shoeColor = 4, 27, color
    look.armColor, look.ringL4, look.ringR4 = color, 3, 2
    Dressing.set(look, "armwear", cut)
    assert(look.armEnd == 3 and look.dress == dress)
    return Armwear.names[cut]
end

-- Compare all lengths on both rigs, then the three surfaces under identical lighting and dye.
Arms.sheet("gala", 9, 2, function(look, view, i)
    local j = (i - 1) % 9 + 1
    local body = i <= 9 and 2 or 1
    view.angle, view.distance = 1.24, body == 1 and 3.64 or 3.32
    return wear(look, body, 22 + j, ({9, 2, 98, 2, 3, 2, 3, 98, 9})[j], j % 2 == 1 and 12 or 30)
end)

for _, color in ipairs({2, 9}) do
    Arms.sheet("gala-stoffe-" .. color, 3, 1, function(look, view, i)
        view.angle, view.distance = 1.33, 1.72
        look.armSide = 3
        local label = wear(look, 2, 22 + i * 3, color, 30)
        look.dressColor = color == 2 and 98 or 9
        return label
    end)
end

Arms.sheet("gala-haende", 6, 2, function(look, view, i)
    local j = (i - 1) % 6 + 1
    local body = i <= 6 and 2 or 1
    view.hand, view.left = true, j == 4
    look.armSide = view.left and 2 or 3
    local label = wear(look, body, ({23, 26, 29, 27, 24, 31})[j], ({2, 2, 9, 3, 9, 98})[j], 30)
    look.dressColor = 98
    if j >= 4 then
        view.emote, view.angle = ({1, 4, 5})[j - 3], ({0.25, 0.53, 1.12})[j - 3]
    end
    return label
end)

Arms.sheet("gala-bewegung", 6, 2, function(look, view, i)
    local j = (i - 1) % 6 + 1
    local body = i <= 6 and 2 or 1
    local large = j % 2 == 0
    look.armSize, look.fullness = large and 9 or 1, large and 9 or 1
    look.build, look.fitness = large and 9 or 1, large and 7 or 1
    view.left, view.emote = not large, large and 4 or 1
    view.angle, view.distance = large and 0.44 or 0.3, large and 4.65 or 3.98
    local label = wear(look, body, 22 + math.ceil(j / 2) * 3, large and 9 or 2, large and 15 or 26)
    return label .. (large and " · Maximum" or " · Minimum")
end)

Arms.sheet("gala-lagen", 6, 2, function(look, view, i)
    local j = (i - 1) % 6 + 1
    local body = i <= 6 and 2 or 1
    view.left, view.angle = j == 4, 1.14
    wear(look, body, ({24, 27, 30, 25, 25, 28})[j], 9, ({30, 30, 30, 29, 29, 28})[j])
    look.dressColor = 2
    if j <= 3 then
        look.armEnd, view.frames = j, 42
        return Armwear.ends[j] .. " · Lauf"
    end
    return ({"Seidenfächer · links", "Seidenfächer · rechts", "Schwanensee"})[j - 3]
end)

-- Keep the existing evening dress fixed when comparing bare skin, Loge and the new satin cut.
Arms.sheet("gala-kontrolle", 3, 1, function(look, view, i)
    view.angle, view.distance = 1.33, 1.72
    wear(look, 2, 25, 9, 9)
    look.armwear = ({1, 10, 25})[i]
    return Armwear.names[look.armwear]
end)

-- Include the whole gown and both hands in the same frame.
for body = 1, 2 do
    Studio.sheet(Arms.renderer, "armwear-gala-kleider-" .. body, 4, 1, function(p, i)
        local look = Look.neutral()
        wear(look, body, ({23, 28, 30, 25})[i], ({2, 2, 9, 98})[i], ({26, 30, 12, 15})[i])
        p.yaw, p.id, p.state.look = i % 2 == 0 and -0.31 or 0.31, 1, Look.encode(look)
        return body == 1 and 5.68 or 5.48, body == 1 and 0.90 or 0.84, 0
    end)
end

-- Use the real shop, including the last page in a small window and the left-only thumbnail.
local function gallery(body, side, index, name)
    local editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
    local original = Look.neutral()
    original.body, original.dress, original.armSide = body, body == 2 and 30 or 12, side
    original.armColor, original.dressColor = body == 2 and 2 or 9, 2
    original.hair, original.ringL4, original.ringR4 = body == 2 and 66 or 2, 3, 2
    local code = Look.encode(original)
    editor:prepare(code)
    editor.mode = "tailor"
    editor:select(5, 26)
    editor:browse(1)
    local picker = editor.picker
    for i, group in ipairs(picker.groups) do
        if group.name == "Abendmode" then picker:filter(i) end
    end
    assert(#picker.ids == 9)
    picker:choose(index)
    local cut = 22 + index
    assert(picker.draft.armwear == cut and picker.draft.armEnd == 3 and not window.visible())
    editor:render(Arms.renderer, 0)
    local tile = assert(picker.tiles[cut])
    assert(tile.view == (side == 2 and "galaL" or "galaR") and tile.avatar.look.dress == original.dress)
    assert(window.screenshot("build/armwear-gala-" .. name .. ".png"))
    window.finish()
    editor:cancel()
    assert(Look.encode(editor.draft) == code and not window.visible())
end
gallery(2, 1, 6, "tailor")
window.resize(560, 420)
for _ = 1, 3 do
    window.begin()
    overlay.clear(0x243b42)
    window.finish()
end
gallery(1, 2, 9, "kompakt")
print("PASS gala | both rigs, three fabrics, three lengths, rings, gestures and gowns")
