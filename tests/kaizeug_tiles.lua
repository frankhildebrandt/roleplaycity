local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local choose = require("tests.jewellery_trial")

-- Run the real shop's isolated fitting and thumbnail camera for all 26 items.
return function(renderer, hats)
    local w, h = window.size()
    for body = 1, 2 do
        window.begin()
        overlay.clear(0x243b42)
        local function row(y, field, first, dyes)
            local width, height = w/#dyes, h/5
            for i, dye in ipairs(dyes) do
                local look, id = Look.neutral(), first+i-1
                look.body, look.hair, look.color = body, 8, 3
                look.outfit, look.top, look.trousers, look.bottom = 8, 66, 8, 14
                look.hatColor, look.armColor, look.beltColor, look.buckleColor = dye, dye, dye, 62
                local picker = assert(choose(look, field, id))
                local r = Layout.rect((i-1)*width+3, y*height+3, width-6, height-6)
                local visible = {}
                Tiles.draw(picker, renderer, r, id, visible)
                assert(visible[id].avatar.look[field] == id)
            end
        end
        row(0, "headwear", 38, {unpack(hats, 1, 6)})
        row(1, "headwear", 44, {unpack(hats, 7, 12)})
        row(2, "mask", 22, {1, 1, 1, 1, 1, 1})
        row(3, "armwear", 35, {39, 2, 23, 89, 53, 30})
        row(4, "belt", 31, {48, 39})
        assert(window.screenshot("build/kaizeug-tiles-" .. body .. ".png"))
        window.finish()
    end
end
