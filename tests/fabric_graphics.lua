local Fabrics = require("games.linden.character.fabrics")
local Preview = require("games.linden.editor.fabric_preview")

assert(os.ensureDirectory("build"))
window.open(960, 960, "Stoffproben", true)
window.limit(0)
assert(not window.visible())

local function sheet(name, first)
    window.begin()
    overlay.clear(0x151e2f)
    for i = 0, 63 do
        local x, y = 120 * (i % 8), 120 * math.floor(i / 8)
        local rect = {x = x+2, y = y+2, cx = x+60, cy = y+60, w = 116, h = 116}
        local color = first and (i * 3) % 16 + 1 or (i < 32 and 1 or 2)
        Preview.draw(rect, Fabrics.palette[color], first and first+i or 1, first and 1 or i%32+2)
    end
    assert(window.screenshot("build/" .. name .. ".png"))
    window.finish()
end

sheet("stoffe", 1)
sheet("stoffe-neu", 65)
sheet("drucke")

-- Exercise material 15 on both bind poses, independently of profile serialisation.
local renderer = Renderer.new(1024, require("engine.client.shader"))
local texture = Surface.new("assets/characters/" .. Fabrics.texture)
local function shirts(name, variant)
    window.begin()
    overlay.clear(0x243b42)
    for body, rigName in ipairs({"male", "female"}) do
        local rig = Rig.new("assets/characters/" .. rigName .. ".glb")
        local pose, shirt = rig:pose(), rig:part("upper4", {}, {})
        for i = 0, 7 do
            local x, y = 240 * (i % 4), 480 * (body - 1) + 240 * math.floor(i / 4)
            overlay.clip(x+2, y+2, 236, 236)
            renderer:studio(2.85, body == 1 and 1.27 or 1.172, 26, x+120, y+120)
            renderer:pose(pose, 0, 0, 0, 0, 0, 0, 0, 0)
            renderer:part(shirt, texture, 15, Fabrics.palette[body], 0, variant(i, body), false)
            renderer:finish()
            overlay.unclip()
        end
    end
    assert(window.screenshot("build/" .. name .. ".png"))
    window.finish()
end

shirts("haekelproben", function(i) return 65 + i end)
shirts("inseldrucke", function(i, body) return 1 + 128 * (25 + i) + 32768 * (body - 1) end)
assert(not window.visible())
print("PASS fabrics | 128 prints, 32 original motifs, crochet and island graphics on both rigs")
