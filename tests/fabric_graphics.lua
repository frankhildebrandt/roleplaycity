local Fabrics = require("games.linden.character.fabrics")
local Preview = require("games.linden.editor.fabric_preview")

window.open(960, 960, "Stoffproben", true)
window.limit(0)
assert(not window.visible())

local function sheet(name, motif)
    window.begin()
    overlay.clear(0x151e2f)
    for i = 0, (motif and 47 or 63) do
        local x, y = 120 * (i % 8), 120 * math.floor(i / 8)
        local rect = {x = x+2, y = y+2, cx = x+60, cy = y+60, w = 116, h = 116}
        local color = motif and (i < 24 and 1 or 2) or (i * 3) % 16 + 1
        Preview.draw(rect, Fabrics.palette[color], motif and 1 or i+1, motif and (i%24 + 2) or 1)
    end
    assert(window.screenshot("build/" .. name .. ".png"))
    window.finish()
end

sheet("stoffe")
sheet("drucke", true)
print("PASS fabrics | 64 prints, 24 original motifs on dark and light swatches")
