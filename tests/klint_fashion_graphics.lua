local Klint = require("games.linden.editor.klint")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Picker = require("games.linden.editor.wardrobe_picker")
local Preview = require("games.linden.editor.preview")
local Tiles = require("games.linden.editor.wardrobe_tiles")

-- Fit every cut through the same preview and native rig loader as the editor.
window.open(1200, 800, "Klint", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local columns, count = 6, 24
local path = arg[3] or "build/klint-fashion"
assert(os.ensureDirectory(path))
for body = 1, 2 do
    local look = Look.neutral()
    look.body = body
    local picker = Picker.klint({draft = look, preview = Preview.new()})
    for start = 1, #Klint.items, count do
        window.begin()
        overlay.clear(0x142428)
        local visible = {}
        for id = start, math.min(start + count - 1, #Klint.items) do
            local x = ((id - start) % columns) * 200
            local y = math.floor((id - start) / columns) * 200
            local r = Layout.rect(x+3, y+3, 194, 194)
            Tiles.draw(picker, renderer, r, id, visible)
            assert(visible[id].player.state.look, Klint.labels[id])
        end
        assert(window.screenshot(("%s/%d-%03d.png"):format(path, body, start)))
        window.finish()
        collectgarbage()
    end
end
print("PASS Klint | 1550 individual wardrobe previews across both rigs")
