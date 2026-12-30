local Roles = require("games.linden.editor.roles")
local Layout = require("games.linden.editor.layout")
local BodyHair = require("games.linden.character.body_hair")
local Fabrics = require("games.linden.character.fabrics")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local Dressing = require("games.linden.editor.dressing")
local Garment = require("games.linden.editor.garment_panel")
local Money = require("games.linden.economy.money")
local Slots = require("games.linden.editor.slots")
local HairPanel = require("games.linden.editor.hair_panel")
local Stature = require("games.linden.character.stature")
local Text = require("games.linden.social.text")
local UI = require("games.linden.ui.panel")
local Panel = {}
local rect, circle, line = overlay.rect, overlay.circle, overlay.line
local paper, soft, ink, mint, gold = 0xfff9ee, 0xb2c5c6, 0x11232a, 0x8ce3c2, 0xffcf8f
local track, border = 0x243b42, 0x365057
local faceAngles = {"Front", "Profil", "F   Freie Sicht"}
local hairAngles = {"1   Front", "2   Profil", "3   Hinten"}

local function centered(font, text, x, y, size, color, spacing)
    local width = font:width(text, size, spacing or 0)
    font:draw(text, math.floor(x - width / 2), math.floor(y - size / 2), size, color, spacing or 0)
end

local function right(font, text, edge, y, size, color)
    font:draw(text, edge - font:width(text, size, 0), y, size, color, 0)
end

local function button(r, color, radius)
    rect(r.x, r.y, r.w, r.h, radius or 10, color)
end

local function chevron(x, y, direction, color)
    line(x + direction * 3, y, x - direction * 3, y - 6, 2.2, color)
    line(x + direction * 3, y, x - direction * 3, y + 6, 2.2, color)
end

local function dice(x, y)
    rect(x - 9, y - 9, 18, 18, 4, mint)
    for i = -1, 1 do circle(x + i * 4, y - i * 4, 1.5, ink) end
end

local function historyButton(area, direction, enabled, hover)
    button(area, enabled and hover and border or 0xda11232a, 9)
    local x, y = area.cx, area.cy - 3
    local color = enabled and mint or 0x607a7d
    chevron(x + direction * 5, y, direction, color)
    local px, py = x - direction * 3, y
    line(x + direction * 8, y, px, py, 2, color)
    for i = 1, 8 do
        local angle = math.pi * i / 8
        local nx, ny = x - direction * (3 + 4.5 * math.sin(angle)), y + 4.5 * (1 - math.cos(angle))
        line(px, py, nx, ny, 2, color)
        px, py = nx, ny
    end
    line(px, py, x + direction * 2, py, 2, color)
end

local function identity(editor, layout)
    if layout.layers and not layout.identityWidth then return end
    local fonts = editor.fonts
    local small = layout.compact
    local pad = small and 16 or 34
    local wardrobe = editor.page == 5 or editor.picker and editor.picker.wardrobe
    if wardrobe and editor.preview.zoom >= 0.5 then
        overlay.glow(pad + 46, pad + 20, small and 130 or 210, small and 80 or 110, 0xcb0d1d24)
    end
    circle(pad + 4, pad + 7, 4, gold)
    local site = editor.site and editor.site.name or "Lindenholm"
    local available = layout.identityWidth or layout.undo.x - 2*pad
    local labelSize = small and 13 or 15
    local spacing = small and 0.5 or 1.5
    labelSize = math.min(labelSize, labelSize * (available-17) / fonts.bold:width(site, labelSize, spacing))
    fonts.bold:draw(site, pad + 17, pad, labelSize, gold, spacing)
    local identity = editor.registration or editor.profile
    local name, size = identity and identity.name or editor.name, small and 22 or 34
    -- Leave the centre of the preview clear even when a close-up fills the entire stage.
    available = math.min(available, layout.stage * (editor.preview.zoom >= 0.5 and 0.31 or 0.40) - pad)
    size = math.max(15, math.min(size, size * available / fonts.serif:width(name, size, 0)))
    if fonts.serif:width(name, size, 0) > available then
        repeat name = Text.erase(name) until #name == 0 or fonts.serif:width(name .. "...", size, 0) <= available
        name = name .. "..."
    end
    fonts.serif:draw(name, pad, pad + 21, size, paper, 0)
end

local function stage(editor, layout, over)
    identity(editor, layout)
    local fonts, zoom, small = editor.fonts, layout.zoom, layout.compact
    local wardrobe = editor.page == 5 or editor.picker and editor.picker.wardrobe
    local history = (editor.picker or editor).history
    if layout.pockets then
        local label = layout.pockets.w > 140 and "B   Taschen & Geld" or layout.pockets.w > 65 and "Taschen" or "B"
        UI.button(fonts.bold, layout.pockets, label, false, small)
    end
    historyButton(layout.undo, -1, #history.past > 0, over(layout.undo))
    historyButton(layout.redo, 1, #history.future > 0, over(layout.redo))
    button(zoom, 0xed11232a, zoom.h / 2)
    local below = editor.page == 4 and editor.section > 1
    for i, label in ipairs({editor.page == 2 and "Oberkörper" or (wardrobe or below) and "Nahansicht" or "Porträt", "Ganzkörper"}) do
        local selected = (editor.preview.zoom >= 0.5) == (i == 1)
        local x = zoom.x + (i - 1) * zoom.w / 2
        if selected then rect(x + 4, zoom.y + 4, zoom.w / 2 - 8, zoom.h - 8, zoom.h / 2, 0x385158) end
        centered(fonts.bold, label, x + zoom.w / 4, zoom.cy, small and 14 or 17, selected and paper or soft)
    end
    if editor.preview.notice then
        local label, size = editor.preview.notice, small and 13 or 16
        local width = fonts.body:width(label, size, 0) + 22
        local top = (layout.angles[1] or zoom).y
        rect(zoom.cx - width / 2, top - 32, width, 25, 12, 0xed11232a)
        centered(fonts.body, label, zoom.cx, top - 19, size, gold)
    end
    local detail = editor.page == 2 and editor.section == 2
    if small and (wardrobe or #layout.sections > 0 or editor.picker) then
        local hint = editor.picker and "Pfeile wählen  ·  Mausrad blättert" or "Q / E   Bereich wechseln"
        if wardrobe and not editor.picker then hint = editor.rack and "Q / E   Platz    ·    Pfeile   Stück" or "Q / E   Platz wechseln    ·    F   Alle Teile" end
        if detail then hint = "Seiten aus Sicht der Figur" end
        if layout.roles and over(layout.roles) then hint = "G   Galerie    ·    T   Nächster Look" end
        local width = fonts.body:width(hint, 12, 0) + 22
        rect(zoom.cx - width / 2, layout.h - 15, width, 15, 7, 0xb411232a)
        centered(fonts.body, hint, zoom.cx, layout.h - 8, 12, paper)
    elseif not small and layout.stage > 490 then
        local hint = "Mit der Maus drehen   ·   Mausrad zum Zoomen"
        if detail then hint = "Seiten aus Sicht der Figur   ·   Rechtsklick zum Zurücksetzen" end
        if editor.page == 3 then hint = "Q / E   Bereich wechseln    ·    Rechtsklick   Regler zurücksetzen" end
        if wardrobe then hint = "Q / E   Platz wechseln    ·    Pfeile   Teil wechseln    ·    F   Alle Teile" end
        if editor.rack and wardrobe then hint = "Q / E   Platz wechseln    ·    Pfeile   Anprobieren    ·    R   Ablegen" end
        if editor.picker then hint = "Pfeile   Anprobieren    ·    Q / E   Gruppe    ·    Eingabe   Behalten    ·    Esc   Zurück" end
        if layout.roles and over(layout.roles) then hint = "G   Galerie    ·    T   Weiter    ·    Umschalt + T   Zurück" end
        if over(layout.undo) or over(layout.redo) then hint = "Z   Rückgängig    ·    Y   Wiederholen" end
        local width = math.min(layout.stage - 16, fonts.body:width(hint, 15, 0) + 24)
        rect((layout.stage - width) / 2, layout.h - 27, width, 22, 11, 0xd411232a)
        UI.label(fonts.body, hint, layout.stage / 2, layout.h - 16, 15, 0xe9f3f0, width - 20, "center")
    end
    for i, area in ipairs(layout.angles) do
        local label = (layout.facial and faceAngles or hairAngles)[i]
        local selected = i == 3 and editor.preview.clear
        if editor.page == 4 then
            selected = editor.preview.zoom >= 0.5 and editor.preview.player.yaw == (i - 1) * math.pi * 0.5
        end
        rect(area.x + 2, area.y, area.w - 4, area.h, 8, selected and mint or over(area) and border or 0xed11232a)
        centered(fonts.bold, label, area.cx, area.cy, small and 13 or 16, selected and ink or paper)
    end
end

local function roles(editor, bar, over)
    button(bar, over(bar) and border or track, 8)
    chevron(bar.x + 19, bar.cy, -1, mint)
    chevron(bar.x + bar.w - 19, bar.cy, 1, mint)
    local title = editor.role and Roles[editor.role][1] or "Outfits"
    local font, size = editor.fonts.bold, bar.h < 42 and 14 or 17
    local hint = editor.role and ("%d/%d"):format(editor.role, #Roles) or "G  Galerie"
    local badge = math.ceil(font:width(hint, size - 2, 0) + 14)
    local width = math.min(bar.w - badge - 76, font:width(title, size, 0))
    local x = bar.cx + (width - badge + 10) / 2
    UI.label(font, title, x - 10 - width / 2, bar.cy, size, paper, width, "center")
    rect(x, bar.cy - size/2 - 3, badge, size + 6, 5, 0x11232a)
    centered(font, hint, x + badge/2, bar.cy, size - 2, mint)
end

local function roll(editor, layout, over)
    local small, area = layout.compact, layout.random
    button(area, over(area) and border or track)
    dice(area.x + (small and 16 or 21), area.cy)
    local label = editor.page == 1 and (editor.mode == "salon" and "Aussehen" or "Alles würfeln")
        or (editor.page == 5 and "Würfeln" or "Nur " .. (editor.page == 4 and layout.sections[editor.section].label or Layout.tabs[editor.page]))
    centered(editor.fonts.bold, label, area.cx + 12, area.cy, small and 14 or 17, paper)
end

local function header(editor, layout, over)
    local fonts, small = editor.fonts, layout.compact
    local diceButton = layout.random
    local title = small and 27 or 40
    local headings = {shop = "Laden", tailor = "Schneider", sheet = "Garderobe", salon = "Friseur", reset = "Neuanfang"}
    local heading = headings[editor.mode] or (editor.page == 5 and "Kleidung" or "Charakter")
    local width = fonts.serif:width(heading, title, 0)
    title = math.min(title, title * (diceButton.x - layout.x - 12) / width)
    fonts.serif:draw(heading, layout.x, diceButton.cy - title * 0.5, title, paper, 0)
    if editor.sheet then
        Garment.owner(editor, layout)
    elseif editor.mode ~= "shop" then
        roll(editor, layout, over)
    end
    if layout.roles then roles(editor, layout.roles, over) end
    if editor.page == 5 and not editor.rack then Garment.draw(editor, layout) end
    for i, tab in ipairs(layout.tabs) do
        local selected = i == editor.page
        local locked = editor.mode == "salon" and i == 5
        if not locked and over(tab) then button(tab, track, 6) end
        local color = locked and 0x647880 or selected and mint or soft
        centered(fonts.bold, Layout.tabs[i], tab.cx, tab.cy - 2, small and 13 or 18, color)
        rect(tab.x, tab.y + tab.h - 3, tab.w, selected and 3 or 1, 0, selected and mint or border)
    end
    for i, item in ipairs(editor.page < 5 and layout.sections or {}) do
        local selected = i == editor.section
        button(item, selected and 0x3e6162 or (over(item) and border or track), 7)
        local size = small and 13 or 16
        while size > 10 and fonts.bold:width(item.label, size, 0) > item.w - 6 do size = size - 1 end
        local color = selected and mint or soft
        UI.label(fonts.bold, item.label, item.cx, item.cy, size, color, item.w - 6, "center")
    end
end

-- A chip shows the chosen dye or pattern without opening the selection.
local function chip(row, value, look, edge)
    local color = row.palette and row.palette[value]
    local fabric = (row.options == Fabrics.prints or row.options == Fabrics.motifs) and value > 1
    if not color and not fabric then return end
    local r = Layout.rect(row.open.x + 8, math.floor(row.cy - edge / 2), edge, edge)
    rect(r.x - 1.5, r.y - 1.5, edge + 3, edge + 3, 5, soft)
    if color then rect(r.x, r.y, edge, edge, 4, color) else Tiles.fabric(look, row, r, value) end
end

local function controls(row, value, font, size, active, look)
    if row.kind == "segments" then
        button(row, track)
        local w = row.w / #row.options
        for i, label in ipairs(row.options) do
            local x = row.x + (i - 1) * w
            if i == value then rect(x + 3, row.y + 3, w - 6, row.h - 6, 7, 0x3e6162) end
            centered(font, label, x + w / 2, row.cy, size, i == value and mint or soft)
        end
    elseif row.kind == "swatches" then
        for i, color in ipairs(row.options) do
            local x = row.x + row.radius + 3 + (i - 1) * row.gap
            if i == value then circle(x, row.cy, row.radius + 3, mint) end
            circle(x, row.cy, row.radius + 1, i == value and ink or border)
            circle(x, row.cy, row.radius - 1, color or ink)
            if not color then
                local offset = row.radius * 0.6
                line(x - offset, row.cy + offset, x + offset, row.cy - offset, 2, soft)
            end
        end
    elseif row.kind == "stepper" then
        button(row, track)
        chevron(row.x + 21, row.cy, -1, mint)
        chevron(row.x + row.w - 21, row.cy, 1, mint)
        if row.open then
            local area = row.open
            rect(area.x, area.y, area.w, area.h, 0, active and border or 0x2a474e)
            local edge = math.floor(math.min(24, area.h * 0.62))
            if look then chip(row, value, look, edge) end
            UI.label(font, row.options[value], row.cx, row.cy, size, paper, area.w - 2 * edge - 22, "center")
        else
            centered(font, row.options[value], row.cx, row.cy, size, paper)
        end
    else
        local y = row.cy - (row.tight and 0 or row.h * 0.17)
        local start, width = row.x + row.inset, row.w - 2 * row.inset
        local step = width / (row.count - 1)
        local x = start + (value - 1) * step
        rect(start, y - 2, width, 4, 2, border)
        rect(start, y - 2, x - start, 4, 2, mint)
        if row.precision then
            local neutral = start + (row.reset - 1) * step
            rect(neutral - 1, y - 5, 2, 10, 1, paper)
        else
            for i = 0, row.count - 1 do circle(row.x + i * step, y, 2.7, i < value and mint or 0x738a8d) end
        end
        circle(x, y, active and 8 or 7, mint)
        circle(x, y, 3, ink)
        if row.tight then return end
        font:draw(row.options[1], row.x, y + 8, size - 2, soft, 0)
        right(font, row.options[#row.options], row.x + row.w, y + 8, size - 2, soft)
    end
end

local function description(row, value, look)
    if row.id == "height" or row.id == "body" then
        return Stature.centimeters(look.body, look.height) .. " cm"
    end
    if row.id == "template" then
        local total = row.count - 1
        return value == 1 and total .. " Vorlagen" or (value - 1) .. " / " .. total
    end
    if row.allows then return end
    if row.steps then return Dressing.locked(look, row.id) and "Immer blickdicht" or row.options[value] end
    if BodyHair.shaved(look, row.id) then return "Glatt rasiert" end
    if row.kind == "stepper" then return value .. " / " .. row.count end
    if row.precision then
        if value == row.reset then return row.id == "neckline" and "Natürlich" or "Neutral" end
        local amount = (value - row.reset) / (value < row.reset and row.reset - 1 or row.count - row.reset)
        return ("%+.0f %%"):format(amount * 100)
    end
    if row.kind == "slider" then
        local delta = value - (row.count + 1) / 2
        if delta == 0 then return "Neutral" end
        if row.tight then return row.options[delta < 0 and 1 or 2] .. " " .. math.abs(delta) end
        return ("%+d"):format(delta)
    end
    return row.names and row.names[value]
end

-- Name the price on the button that leads to the till.
local function purchase(editor)
    if editor.mode ~= "shop" and editor.mode ~= "tailor" or not editor.profile then return end
    local total = 0
    for _, order in ipairs(editor:orders()) do total = total + order.price end
    if total == 0 then return "Anziehen" end
    return (editor.mode == "shop" and "Kaufen   " or "Beauftragen   ") .. Money.format(total)
end

function Panel.draw(editor, layout, renderer)
    local mx, my = input.position()
    local function over(r) return Layout.contains(r, mx, my) end
    local fonts, size = editor.fonts, layout.fontSize
    stage(editor, layout, over)
    rect(layout.stage, 0, layout.w - layout.stage, layout.h, 0, ink)
    rect(layout.stage, 0, 1, layout.h, 0, border)
    if editor.picker then return editor.picker:draw(layout, fonts, renderer) end
    header(editor, layout, over)
    if editor.page == 5 and editor.rack then editor.rack:draw(layout, fonts, renderer) end
    for i, row in ipairs(layout.rows) do
        local value = Dressing.value(editor.draft, row.id) or editor.template
        local active = over(row) or (editor.keyboard and editor.row == i)
        local title = row.label
        local detail = description(row, value, editor.draft)
        if row.beside then
            UI.label(fonts.bold, row.steps and detail or title, row.beside.x, row.cy, size, active and mint or paper, row.beside.w)
        elseif row.clear then
            local r = row.clear
            local word = Slots.garment(row.id) and "Ablegen" or "Original"
            local worn = row.reset ~= value
            UI.label(fonts.bold, title, row.x, r.cy, size, active and mint or paper, row.w * 0.54)
            UI.label(fonts.body, row.allows and "Alle" or ("Alle %d"):format(row.count), r.x - 6, r.cy, size-1, mint, row.w * 0.20, "right")
            if worn then UI.label(fonts.bold, word, r.x+r.w, r.cy, size-1, gold, r.w-4, "right") end
        elseif row.open then
            title = title .. "   " .. detail
            HairPanel.shortcut(fonts.body, "Alle anzeigen", i == editor:listed() and "F", row.x + row.w, row.top + size / 2,
                               size - 1, mint, true)
        elseif detail then
            right(fonts.body, detail, row.x + row.w, row.top, size - 1, soft)
        end
        if not row.clear and not row.beside then fonts.bold:draw(title, row.x, row.top, size, active and mint or paper, 0) end
        controls(row, value, fonts.bold, size, active, editor.page == 5 and editor.draft)
    end
    local cancel, save = layout.cancel, layout.save
    rect(layout.x, layout.footer, layout.size, 1, 0, border)
    button(cancel, over(cancel) and border or track)
    button(save, over(save) and 0xb5f4dd or mint)
    local verbs = {sheet = "Outfit speichern", reset = "Figur ersetzen", start = "Losspielen"}
    centered(fonts.bold, editor.registration and "Zurück" or "Abbrechen", cancel.cx, cancel.cy, size, paper)
    UI.label(fonts.bold, verbs[editor.mode] or purchase(editor) or "Speichern", save.cx, save.cy, size, ink, save.w-10, "center")
end

return Panel
