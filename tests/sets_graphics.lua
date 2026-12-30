local Basics = require("games.linden.closet.basics")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Piece = require("games.linden.closet.piece")
local Preview = require("games.linden.editor.preview")
local Sets = require("games.linden.closet.sets")
local Tiles = require("games.linden.editor.wardrobe_tiles")

-- Photograph every set on both bodies, from the front and from behind: check3d sets [directory].
window.open(1500, 500, "Sets", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local path = arg[3] or "build/sets"
assert(os.ensureDirectory(path))

local function dress(set, body)
    local look = Look.neutral()
    look.body = body
    Basics.strip(look)
    look.lower = 4
    for _, part in ipairs(set.articles) do Piece.wear(look, part.content) end
    return look
end

local function pose(look, yaw)
    local preview = Preview.new()
    preview:frame("full", look)
    preview.player.yaw, preview.player.state.look = yaw, preview:selection(look)
    preview.avatar:animate(preview.player, 0)
    return preview
end

local count = 0
for shop, sets in pairs(Sets.shops) do
    for start = 1, #sets, 2 do
        window.begin()
        overlay.clear(0x142428)
        for i = start, math.min(start + 1, #sets) do
            for column = 0, 3 do
                local r = Layout.rect(column * 187.5 + (i - start) * 750 + 3, 3, 181, 494)
                local yaw = column < 2 and 0.3 or math.pi - 0.3
                Tiles.draw({tiles = {pose(dress(sets[i], column % 2 + 1), yaw)}}, renderer, r, 1, {})
                count = count + 1
            end
        end
        assert(window.screenshot(("%s/%s-%d.png"):format(path, shop, start)))
        window.finish()
    end
end
assert(count == 80)
print("PASS sets | every set on both bodies, front and back")
