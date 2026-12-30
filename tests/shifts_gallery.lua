local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Style = require("games.linden.editor.style")

-- Exercise real thumbnails and the fitting mirror without connecting a client or saving the trial.
return function(renderer, dressed)
    local editor = Editor.new({name = "Mika", hidden = true}, require("engine.client.fonts").new())
    local choices = {foundation = 3, briefs = 1, stockingLength = 2, socks = 4}
    for page, section in ipairs(Style) do
        local field = section[1][1]
        local choice = choices[field]
        if choice then
            local look = dressed(page % 2 + 1, 1)
            look.socks = 5
            local original = Look.encode(look)
            editor:prepare(original)
            editor.mode = "tailor"
            editor:select(5, page)
            editor:browse(1)
            local picker = editor.picker
            picker:arrange("brands")
            for i, group in ipairs(picker.groups) do
                if group.name == "Rollenmode" then picker:filter(i) end
            end
            assert(picker.groups[picker.group].name == "Rollenmode")
            picker:choose(choice)
            editor:render(renderer, 0)
            assert(window.screenshot("build/rollenmode-anprobe-" .. field .. ".png"))
            window.finish()
            assert(picker.tiles[picker:chosen()] and Look.encode(editor.draft) == original)
            editor:cancel()
        end
    end
end
