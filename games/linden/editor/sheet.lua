local Dressing = require("games.linden.editor.dressing")
local Ownership = require("games.linden.character.ownership")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local Sheet = {}
Sheet.__index = Sheet

-- The home wardrobe uses the normal garment panel but only offers what its owner has bought.
function Sheet.new(editor, duty)
    editor.preview.zoom = 0
    editor.page = 5
    editor.section, editor.row = Slots.start(editor.draft, Slots.of(8))
    return setmetatable({editor = editor, duty = duty, choices = {}}, Sheet)
end

function Sheet:entry()
    local editor = self.editor
    local rows = Slots.rows(editor.draft, editor.section)
    return rows[editor.row] or rows[1]
end

-- Keep the chosen angle until the selected item needs a different close-up.
function Sheet:locate(field)
    local editor, entry = self.editor, Slots.entry(field)
    editor.section, editor.row = entry.section, Slots.position(editor.draft, field)
    if self.duty or editor.preview.view == entry.view then return end
    editor.preview:frame(entry.view, editor.draft)
end

function Sheet:has(field, choice)
    return Ownership.has(self.editor.profile.owned, Dressing.slot(field, choice))
end

-- List the owned choices of a row once per purchase, however large the catalogue grows.
function Sheet:owned(field)
    local owned = self.editor.profile.owned
    if self.record ~= owned then self.record, self.choices = owned, {} end
    if self.choices[field] then return self.choices[field] end
    local entry, ids = Slots.entry(field), {}
    for id = 1, #Style[entry.section][entry.row][4] do
        if self:has(field, id) then ids[#ids + 1] = id end
    end
    self.choices[field] = ids
    return ids
end

-- Remember the last worn item so that one key can take it off and put it back on.
function Sheet:remember(field)
    local value = Dressing.value(self.editor.draft, field)
    if value ~= Ownership.empty(field) then self.editor.remember[field] = value end
end

function Sheet:wear(choice, field)
    field = field or self:entry()[1]
    if self.duty or not self:has(field, choice) then return end
    self:remember(field)
    Dressing.set(self.editor.draft, field, choice)
end

-- A direction walks through the owned variants. Without one the item goes off or back on.
function Sheet:choice(direction)
    local editor, field = self.editor, self:entry()[1]
    local value, empty = Dressing.value(editor.draft, field), Ownership.empty(field)
    local previous = editor.remember[field]
    if not direction and Dressing.toggleable(field) then
        if value ~= empty then return empty end
        if previous and self:has(field, previous) then return previous end
    end
    local ids = self:owned(field)
    for i, id in ipairs(ids) do
        if id == value then return ids[(i - 1 + (direction or 1)) % #ids + 1] end
    end
    return ids[1]
end

function Sheet:change(direction)
    if not self.duty then self:wear(self:choice(direction)) end
end

return Sheet
