local Dressing = require("games.linden.editor.dressing")
local History = require("games.linden.editor.history")
local Layout = require("games.linden.editor.layout")
local Panel = require("games.linden.editor.hair_panel")
local Picker = {layout = Panel.layout, draw = Panel.draw}
Picker.__index = Picker

-- Undo can return to a cut outside the current filters. Keep any compatible filter.
local function restore(picker, id)
    local cut = picker.catalogue.cuts[id]
    Dressing.set(picker.draft, picker.catalogue.field, id)
    picker:filter(picker.length == cut[2] and picker.length or 0, picker.style == cut[3] and picker.style or 0)
end

-- Browse the hairstyles or the beards. Only the accepted cut enters the editor's draft and history.
function Picker.new(draft, catalogue)
    local copy = {}
    for field, value in pairs(draft) do copy[field] = value end
    local self = setmetatable({draft = copy, catalogue = catalogue}, Picker)
    self.history = History.new(self.chosen, restore)
    self:filter(0, 0)
    return self
end

function Picker:chosen()
    return Dressing.value(self.draft, self.catalogue.field)
end

function Picker:filter(length, style)
    self.length, self.style = length, style
    self.ids, self.index, self.first, self.wheel = {}, nil, nil, 0
    for id, cut in ipairs(self.catalogue.cuts) do
        if (length == 0 or length == cut[2]) and (style == 0 or style == cut[3]) then
            self.ids[#self.ids + 1] = id
            if id == self:chosen() then self.index = #self.ids end
        end
    end
end

function Picker:scroll(by)
    self.first = math.max(1, math.min(self.first + by, #self.ids - self.capacity + 1))
end

function Picker:selectionVisible()
    return self.first and self.index and self.index >= self.first and self.index < self.first + self.capacity
end

-- Preserve a scrolled list unless the current selection needs to move with the window.
function Picker:resize(capacity)
    if self.first and self.capacity == capacity then return end
    if not self.first or self:selectionVisible() then self.first = (self.index or 1) - math.floor(capacity / 2) end
    self.capacity = capacity
    self:scroll(0)
end

function Picker:choose(index)
    if not self.ids[index] or self.index == index then return end
    self.history:record(self)
    self.index = index
    Dressing.set(self.draft, self.catalogue.field, self.ids[index])
    if self.first then self.first = math.max(index - self.capacity + 1, math.min(index, self.first)) end
end

function Picker:click(l, x, y)
    local function hit(area) return Layout.contains(area, x, y) end
    if l.reset and hit(l.reset) then return self:filter(0, 0) end
    if hit(l.previous) then return self:scroll(-self.capacity) end
    if hit(l.next) then return self:scroll(self.capacity) end
    for i, area in ipairs(l.lengths) do
        if hit(area) then return self:filter(i - 1, self.style) end
    end
    for i, area in ipairs(l.styles) do
        if hit(area) then return self:filter(self.length, i - 1) end
    end
    for i, area in ipairs(l.rows) do
        if hit(area) then return self:choose(self.first + i - 1) end
    end
end

local function pressed(k)
    return input.pressed(k) or input.repeated(k)
end

function Picker:control(l, x)
    local step = input.down(key.shift) and -1 or 1
    if input.pressed(string.byte("Q")) then return self:filter((self.length + step) % #l.lengths, self.style) end
    if input.pressed(string.byte("E")) then return self:filter(self.length, (self.style + step) % #l.styles) end
    if input.pressed(string.byte("R")) then return self:filter(0, 0) end
    if pressed(key.left) then return self:scroll(-self.capacity) end
    if pressed(key.right) then return self:scroll(self.capacity) end
    local by = pressed(key.down) and 1 or pressed(key.up) and -1 or 0
    if by ~= 0 and #self.ids > 0 then
        if not self:selectionVisible() then return self:choose(by > 0 and self.first or self.first + #l.rows - 1) end
        return self:choose((self.index + by - 1) % #self.ids + 1)
    end
    if x >= l.stage then
        local rows, fraction = math.modf(self.wheel - input.wheel())
        self.wheel = fraction
        if rows ~= 0 then self:scroll(rows) end
    end
end

return Picker
