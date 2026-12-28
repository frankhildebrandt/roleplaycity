local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Style = require("games.linden.editor.style")
local Panel = require("games.linden.ui.panel")
local Inventory = require("games.linden.economy.ui")
local Sheet = {}
Sheet.__index = Sheet

local titles = {"Outfit", "Kopf", "Extras", "Ring L", "Ring R"}
local pages = {
    {"outfit", "dye", "jacket", "trousers", "pants", "lower"},
    {"hat", "glasses", "mask", "earL", "earR", "neck"},
    {"gloves", "wristL", "wristR"},
    {}, {},
}
for i = 1, 5 do pages[4][i], pages[5][i] = "ringL" .. i, "ringR" .. i end
local views = {"full", "head", "hands", "ringsL", "ringsR"}
local function addPage(section)
    local fields = {}
    for j, entry in ipairs(section) do fields[j] = entry[1] end
    pages[#pages + 1] = fields
    titles[#pages], views[#pages] = section.title, section.view
end
for i = 8, #Style do addPage(Style[i]) end
addPage(Style[4])
local entries = {}
for _, section in ipairs(Style) do
    for _, row in ipairs(section) do entries[row[1]] = row end
end

function Sheet.new(editor)
    editor.preview.zoom = 0
    return setmetatable({editor = editor, page = 1, row = 1}, Sheet)
end

function Sheet:layout()
    local view = self.editor.preview.view
    local zoom = view and view ~= "full" and not self.duty
    return Panel.layout(#pages, #pages[self.page], zoom)
end

function Sheet:switch()
    local l = self:layout()
    local w, h = math.min(192, l.stage - 2*l.pad), l.small and 31 or 41
    return {x = l.pad, y = l.titleY-h/2, w = w, h = h, cx = l.pad+w/2, cy = l.titleY}
end

function Sheet:select(page)
    self.page = (page - 1) % #pages + 1
    self:focus(1)
end

-- Keep the chosen angle until the selected item needs a different close-up.
function Sheet:focus(row)
    self.row = row
    if self.duty then return end
    local entry = entries[pages[self.page][row]]
    local view = entry.view or views[self.page]
    local preview = self.editor.preview
    if preview.view ~= view then preview:frame(view, self.editor.draft) end
end

-- Toggle the last worn item or cycle through the variants this character actually owns.
function Sheet:change(direction)
    if self.duty then return end
    local editor, field = self.editor, pages[self.page][self.row]
    local value = Dressing.value(editor.draft, field)
    local limit = Look.limits[field] or #entries[field][4]
    local empty, owned = Ownership.empty(field), editor.profile.owned
    local previous = editor.remember[field]
    if not direction and Dressing.toggleable(field) then
        if value ~= empty then
            editor.remember[field] = value
            Dressing.set(editor.draft, field, empty)
            return
        elseif previous and Ownership.has(owned, Dressing.slot(field, previous)) then
            Dressing.set(editor.draft, field, previous)
            return
        end
    end
    for step = 1, limit do
        local choice = (value - 1 + (direction or 1) * step) % limit + 1
        if Ownership.has(owned, Dressing.slot(field, choice)) then
            if value ~= empty then editor.remember[field] = value end
            Dressing.set(editor.draft, field, choice)
            return
        end
    end
end

function Sheet:control()
    local editor, pressed = self.editor, input.pressed
    if pressed(key.escape) or pressed(string.byte("I")) then return editor:cancel() end
    if editor.economy and (pressed(string.byte("B")) or input.clicked(0) and Panel.hit(self:switch(), input.position())) then
        editor.inventory = Inventory.new(editor)
        return
    end
    if pressed(key.enter) then return editor:save() end
    if pressed(key.tab) or pressed(string.byte("E")) then return self:select(self.page + 1) end
    if pressed(string.byte("Q")) then return self:select(self.page - 1) end
    local n = #pages[self.page]
    if pressed(key.up) then self:focus((self.row-2) % n + 1) end
    if pressed(key.down) then self:focus(self.row % n + 1) end
    if pressed(key.left) then return self:change(-1) end
    if pressed(key.right) then return self:change(1) end
    if pressed(key.space) then return self:change() end
    local layout, x, y = self:layout(), input.position()
    if Panel.hit(layout.zoom, x, y) and input.clicked(0) then
        editor.preview.zoom = editor.preview.zoom >= 0.5 and 0 or 1
        return
    end
    if x < layout.stage then
        local view = editor.preview
        if input.mouse(0) then view.player.yaw = view.player.yaw + input.delta() * 0.011 end
        view.zoom = math.max(0, math.min(1, view.zoom + input.wheel() * 0.12))
    end
    local click = input.clicked(0)
    if editor.profile.reset and (pressed(string.byte("N")) or click and x >= layout.x and
        x < layout.x + layout.size and math.abs(y - layout.note) < (layout.small and 12 or 16)) then
        return editor:confirmReset()
    end
    if not click then return end
    if Panel.hit(layout.back, x, y) then return editor:cancel() end
    if Panel.hit(layout.next, x, y) then return editor:save() end
    for i, area in ipairs(layout.tabs) do if Panel.hit(area, x, y) then return self:select(i) end end
    for i, area in ipairs(layout.rows) do
        if Panel.hit(area, x, y) then
            self:focus(i)
            return self:change(x < area.x+34 and -1 or x > area.x+area.w-34 and 1 or nil)
        end
    end
end

function Sheet:draw(layout)
    local editor, label = self.editor, Panel.label
    local profile, fonts, size = editor.profile, editor.fonts, layout.small and 14 or 17
    local mint, paper, soft = 0x91e2c6, 0xfff9ee, 0xb8c9cd
    local rank = require("games.linden.duty.ranks")[self.duty]
    Panel.draw(layout, fonts, profile.name, rank or profile.age .. " Jahre", titles, self.page)
    if editor.economy then Panel.button(fonts.bold, self:switch(), "B   Taschen & Geld", true, layout.small) end
    for i, area in ipairs(layout.rows) do
        local field = pages[self.page][i]
        local row, value = entries[field], Dressing.value(editor.draft, field)
        local labels = row[5] or row[4]
        local empty = Ownership.empty(field) == value
        Panel.row(area, i == self.row)
        label(fonts.bold, row[2], area.x+34, area.cy, size, paper, area.w*0.49-34)
        label(fonts.body, labels[value], area.x+area.w-34, area.cy, size, empty and soft or mint, area.w*0.49-34, "right")
        for _, dir in ipairs(rank and {} or {-1, 1}) do
            local x, y = area.cx + dir * (area.w/2 - 18), area.cy
            overlay.line(x, y-5, x+dir*4, y, 2, mint)
            overlay.line(x, y+5, x+dir*4, y, 2, mint)
        end
    end
    if layout.zoom.w > 0 then
        local zoom, preview = layout.zoom, editor.preview
        local target = preview.zoom >= 0.5 and "Ganzkörper" or "Nahansicht"
        Panel.button(fonts.bold, zoom, target, false, layout.small)
        if preview.notice then
            label(fonts.body, preview.notice, zoom.cx, zoom.y - 14, size-1, 0xffc399, layout.stage - 16, "center")
        end
    end
    local hint = profile.reset and "N   Neuanfang mit Discord-Freigabe" or "Klick oder Leertaste   An- und ablegen"
    if rank and not profile.reset then hint = "Zivilkleidung   ·   Wechsel mit K in der Umkleide" end
    label(fonts.bold, hint, layout.x, layout.note, size-1, profile.reset and 0xffc399 or soft, layout.size)
    Panel.button(fonts.bold, layout.back, "Abbrechen", false, layout.small)
    Panel.button(fonts.bold, layout.next, rank and "Schließen" or "Übernehmen", true, layout.small)
end

return Sheet
