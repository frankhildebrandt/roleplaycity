local Dressing = require("games.linden.editor.dressing")
local Finishes = require("games.linden.editor.finishes")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")
local Tiles = require("games.linden.editor.wardrobe_tiles")

-- Fit every tailored cut through the same preview and native rig loader as the editor.
window.open(1200, 800, "Klint", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local columns, count, total = 6, 24, 0
local path = arg[3] or "build/klint-fashion"
assert(os.ensureDirectory(path))

local function page(picker, ids, start)
    window.begin()
    overlay.clear(0x142428)
    local visible = {}
    for i = start, math.min(start + count - 1, #ids) do
        local x, y = (i - start) % columns * 200, math.floor((i - start) / columns) * 200
        Tiles.draw(picker, renderer, Layout.rect(x+3, y+3, 194, 194), ids[i], visible)
        assert(visible[ids[i]].player.state.look, picker.catalogue.labels[ids[i]])
        total = total + 1
    end
    assert(window.screenshot(("%s/%d-%s-%03d.png"):format(path, picker.draft.body, picker.catalogue.field, start)))
    window.finish()
    collectgarbage()
end

for body = 1, 2 do
    for _, section in ipairs(Style) do
        local entry, ids = section[1], {}
        for id = 1, #entry[4] do
            if Dressing.slot(entry[1], id) ~= "shoes" and Finishes.occasion(entry[1], id) then ids[#ids + 1] = id end
        end
        local look = Look.neutral()
        look.body = body
        local picker = Picker.new(look, entry, section.view)
        for start = 1, #ids, count do page(picker, ids, start) end
    end
end
assert(total == 2896)
print("PASS Klint | " .. total .. " individual wardrobe previews across both rigs")
