local Look = require("games.linden.character.look")
local Catalog = require("games.linden.editor.catalog")
local Picker = require("games.linden.editor.wardrobe_picker")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local UI = require("games.linden.ui.panel")
local Variants = {}
local mint, soft, ink = 0x91e2c6, 0xb8c9cd, 0xf511232a

-- Reuse the owned-only catalogue and its fitted thumbnails until the outfit changes.
local function catalogue(editor)
    local sheet, rows = editor.sheet, Catalog.rows(5, editor.section)
    local entry, picker = rows[editor.row], sheet.variants
    local owned = editor.profile.owned
    if picker and picker.entry == entry and picker.source == Look.encode(editor.draft) and picker.owned == owned then
        return picker
    end
    picker = Picker.new(editor.draft, entry, rows.view, owned)
    picker.all = sheet:owned(entry[1])
    for i, id in ipairs(picker.all) do
        if id == picker:chosen() then picker.position = i end
    end
    sheet.variants = picker
    return picker
end

-- Keep the selector between the slot columns and above the zoom and jacket buttons.
function Variants.layout(editor, l)
    if editor.sheet:entry()[3] == "slider" then return end
    local picker = catalogue(editor)
    local ids, index = picker.all, picker.position or 1
    if #ids < 2 then return end
    local gear = l.gear[1]
    local room = l.stage - 2 * (gear.x + gear.w + 6)
    local tile = l.h >= 785 and 64 or 47
    local count = math.min(5, #ids, math.floor((room - 68) / (tile+4)))
    local compact = l.h < 565 or count < 2
    local width = math.min(room, compact and 260 or math.max(224, count*(tile+4)+68))
    local height = compact and 38 or tile + 35
    local bottom = l.previewBottom or (l.zoom.y)
    local r = UI.rect((l.stage-width)/2, bottom-height-6, width, height)
    l.variants, l.previewBottom = r, r.y - 3
    r.left = UI.rect(r.x, r.y, 30, height)
    r.right = UI.rect(r.x+r.w-30, r.y, 30, height)
    if compact then return end
    local start = math.max(1, math.min(index - math.floor(count/2), #ids-count+1))
    for i = 1, count do
        local x = r.cx - count*(tile+4)/2 + (i-1)*(tile+4) + 2
        local box = UI.rect(x, bottom-12-tile, tile, tile)
        box.id = ids[start+i-1]
        r[i] = box
    end
end

function Variants.control(editor, l, x, y)
    local r = l.variants
    if not r or not UI.hit(r, x, y) then return end
    local wheel, sheet = input.wheel(), editor.sheet
    local field = sheet.variants.entry[1]
    if wheel ~= 0 then
        editor:set(field, sheet:choice(wheel > 0 and -1 or 1))
    elseif input.clicked(0) then
        if UI.hit(r.left, x, y) then
            editor:set(field, sheet:choice(-1))
        elseif UI.hit(r.right, x, y) then
            editor:set(field, sheet:choice(1))
        else
            for _, tile in ipairs(r) do
                if UI.hit(tile, x, y) then
                    editor:set(field, tile.id)
                    return true
                end
            end
            editor:browse(editor.row)
        end
    end
    return true
end

function Variants.draw(editor, l, renderer)
    local r, picker = l.variants, editor.sheet.variants
    local fonts, visible = editor.fonts, {}
    local mx, my = input.position()
    overlay.rect(r.x, r.y, r.w, r.h, 10, ink)
    local active = picker:chosen()
    local name = picker.catalogue.labels[active]
    for _, tile in ipairs(r) do
        local hot = UI.hit(tile, mx, my)
        if hot then name = picker.catalogue.labels[tile.id] end
        local color = hot and 0xffc399 or tile.id == active and mint or 0x39535b
        overlay.rect(tile.x-2, tile.y-2, tile.w+4, tile.h+4, 8, color)
        Tiles.draw(picker, renderer, tile, tile.id, visible)
    end
    picker.tiles = visible
    local cy, count = #r > 0 and r.y+13 or r.cy, #picker.all
    local text = ("%s   ·   %d/%d"):format(name, picker.position or 0, count)
    UI.label(fonts.bold, text, r.cx, cy, l.compact and 13 or 15, mint, r.w-55, "center")
    for _, dir in ipairs({-1, 1}) do
        local button = dir < 0 and r.left or r.right
        local x = button.cx
        local color = UI.hit(button, mx, my) and 0xffc399 or soft
        overlay.line(x-dir*2, r.cy-5, x+dir*3, r.cy, 2, color)
        overlay.line(x-dir*2, r.cy+5, x+dir*3, r.cy, 2, color)
    end
end

return Variants
