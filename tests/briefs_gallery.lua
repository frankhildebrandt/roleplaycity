local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")

-- Try the cuts in the real shop. The preview must not change the stored outfit.
return function(renderer, fonts)
    local editor = Editor.new({name = "Mika", hidden = true}, fonts)
    for page, family in ipairs({"Tangas", "Stringtangas", "Taillenslips"}) do
        local body = page == 1 and 1 or 2
        local look = Look.neutral()
        look.body, look.skin, look.outfit, look.trousers = body, 2, 4, 4
        look.briefs, look.briefsColor = 5, body == 1 and 14 or 47
        local original = Look.encode(look)
        editor:prepare(original)
        editor.mode = "tailor"
        editor:select(5, 13)
        editor:browse(1)
        local picker = editor.picker
        for i, group in ipairs(picker.groups) do
            if group.name == family then picker:filter(i) end
        end
        assert(picker.groups[picker.group].name == family)
        local start, count = 18 + 4 * page, page == 3 and 3 or 4
        for id = start, start + count - 1 do
            for i, cut in ipairs(picker.ids) do
                if cut == id then picker:choose(i) end
            end
            assert(picker:chosen() == id and Look.decode(Look.encode(picker.draft)).briefs == id)
        end
        picker:choose(page == 3 and 5 or 2)
        editor:render(renderer, 0)
        assert(window.screenshot("build/briefs-shop-" .. page .. ".png"))
        window.finish()
        assert(Look.encode(editor.draft) == original)
        for id = start, start + count - 1 do
            local tile = assert(picker.tiles[id])
            assert((tile.player.yaw == math.pi) == (page ~= 3))
            assert(tile.avatar.look.briefs == id and tile.avatar.look.outfit == 8)
        end
        editor:cancel()
    end
    print("PASS briefs | shop categories, covered fitting and all eleven thumbnails")
end
