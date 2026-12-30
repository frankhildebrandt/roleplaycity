local Picker = require("games.linden.editor.wardrobe_picker")
local Style = require("games.linden.editor.style")
local rows = {}
for _, page in ipairs(Style) do
    for _, row in ipairs(page) do rows[row[1]] = {row, row.view or page.view} end
end

-- Drive the same filtered rows as the shop, including the two separate eyewear families.
return function(look, key, cut, owned)
    local row, view = unpack(rows[key])
    local picker = Picker.new(look, row, view, owned)
    picker:arrange("brands")
    for g, group in ipairs(picker.groups) do
        for i, id in ipairs(group.ids) do
            if id == cut then
                picker:filter(g)
                picker:choose(i)
                assert(picker:chosen() == cut)
                return picker
            end
        end
    end
end
