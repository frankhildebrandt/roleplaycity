local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Garments = require("games.linden.editor.garment_groups")
local History = require("games.linden.editor.history")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Roles = require("games.linden.editor.roles")
local Pieces = require("games.linden.character.separates")
local Panel = require("games.linden.editor.wardrobe_panel")
local Picker = {layout = Panel.layout, draw = Panel.draw, wardrobe = true}
Picker.__index = Picker

-- Filter both the family row and its variants. A wardrobe never offers a shop-only article.
local function choices(entry, owned)
    local groups = {}
    local function group(name, ids, brand)
        local choices = {}
        for _, id in ipairs(ids) do
            if not owned or Ownership.has(owned, Dressing.slot(entry[1], id)) then
                choices[#choices + 1] = id
            end
        end
        if #choices > 0 then groups[#groups + 1] = {name = name, ids = choices, brand = brand} end
    end
    local families = entry[4] == Fabrics.prints and Fabrics.families or Garments[entry[1]]
    if entry[4] == Fabrics.palette or entry[4] == Fabrics.custom then
        local custom = entry[4] == Fabrics.custom
        for i, f in ipairs(Fabrics.colorFamilies) do
            local ids = custom and i == 1 and {1} or {}
            for _, value in ipairs(f.ids) do ids[#ids + 1] = custom and value + 1 or value end
            group(f.name, ids)
        end
    elseif families then
        for _, f in ipairs(families) do group(f.name, f.ids, f.brand) end
    else
        local ids = {}
        for i = 1, #entry[4] do ids[i] = i end
        group(entry[2], ids)
    end
    return groups
end

function Picker:chosen()
    return self.piece or self.role or Dressing.value(self.draft, self.catalogue.field)
end

function Picker:filter(group)
    self.group, self.ids, self.first, self.index = group, self.groups[group].ids, 1, nil
    local id = self:chosen()
    for i, value in ipairs(self.ids) do
        if value == id then self.index, self.first = i, i end
    end
end

-- Every trial starts at the same outfit. Merely paging past a one-piece must not clear other layers.
function Picker:trial(id, tile)
    local look = Look.decode(self.source)
    if self.piece then return self.line.fit(look, id) end
    if self.role then return Roles.fit(look, id) end
    if tile then Pieces.unpack(look) end
    Dressing.set(look, self.catalogue.field, id)
    return look
end

local function select(picker, id)
    picker.draft = picker:trial(id)
    if picker.role then picker.role = id end
    if picker.piece then
        picker.piece = id
        if id > 0 then
            local item = picker.line.items[id]
            if item.section ~= picker.current then picker.related[item.section].select() end
            local slot = item.slot
            picker.preview:frame(slot.view, picker.draft)
            picker.preview.zoom = 1
            picker:filter(picker.group)
            if not picker.index then picker:filter(1) end
            return
        end
    end
    picker.index = nil
    for i, group in ipairs(picker.groups) do
        for _, value in ipairs(group.ids) do
            if value == id then return picker:filter(i) end
        end
    end
end

function Picker.new(draft, entry, view, owned)
    local field, options = entry[1], entry[4]
    local self = setmetatable({
        source = Look.encode(draft), groups = choices(entry, owned), tiles = {}, wheel = 0,
        catalogue = {field = field, title = entry[2], labels = entry[5] or options, view = entry.view or view},
        print = options == Fabrics.prints, motif = options == Fabrics.motifs,
        palette = entry[3] == "swatches" and options, empty = Ownership.empty(field),
    }, Picker)
    self.history = History.new(self.chosen, select)
    select(self, Dressing.value(draft, field))
    if not self.group then self:filter(1) end
    return self
end

-- A gallery trial keeps the personal draft through paging, undo and switches between collections.
function Picker.gallery(editor)
    local original = editor.role and editor.custom or editor.draft
    local self = setmetatable({
        source = Look.encode(original), groups = Roles.groups, tiles = {}, wheel = 0,
        catalogue = {title = "Rollenlooks", labels = Roles.labels, view = "full"},
        role = editor.role or 0, empty = 0, beforeZoom = editor.preview.zoom,
    }, Picker)
    self.history = History.new(self.chosen, select)
    select(self, self.role)
    if not self.group then self:filter(1) end
    return self
end

-- The collection shares the normal fitting room, but each tile can target a different garment.
function Picker.klint(editor, section)
    local line = require("games.linden.editor.klint")
    local self = setmetatable({
        source = Look.encode(editor.draft), draft = editor.draft, tiles = {}, wheel = 0,
        catalogue = {title = "Klint", labels = line.labels}, piece = 0, empty = 0,
        line = line, preview = editor.preview, related = {}, beforeZoom = editor.preview.zoom,
    }, Picker)
    for i, category in ipairs(line.sections) do
        self.related[i] = {name = category.name, select = function()
            self.current = i
            self.groups = {{name = "Alle · " .. #category.ids, ids = category.ids}}
            for _, group in ipairs(category.groups) do self.groups[#self.groups + 1] = group end
            self.catalogue.title = "Klint · " .. category.name
            self:filter(1)
        end}
    end
    self.history = History.new(self.chosen, select)
    self.related[section or 1].select()
    return self
end

function Picker:choose(index)
    if not self.ids[index] or index == self.index then return end
    self.history:record(self)
    select(self, self.ids[index])
end

function Picker:reset()
    if self:chosen() == self.empty then return end
    self.history:record(self)
    select(self, self.empty)
end

function Picker:scroll(by)
    self.first = math.max(1, math.min(self.first + by * self.capacity, #self.ids))
end

function Picker:click(l, x, y)
    local function hit(area) return Layout.contains(area, x, y) end
    if hit(l.reset) then return self:reset() end
    if hit(l.previous) then return self:scroll(-1) end
    if hit(l.next) then return self:scroll(1) end
    for _, area in ipairs(l.groups) do
        if hit(area) then
            if area.related then return self.related[area.index].select() end
            return self:filter(area.index)
        end
    end
    for i, area in ipairs(l.rows) do
        if hit(area) then return self:choose(self.first + i - 1) end
    end
end

local function pressed(k)
    return input.pressed(k) or input.repeated(k)
end

function Picker:control(l, x)
    if input.pressed(string.byte("R")) then return self:reset() end
    if self.related and pressed(key.tab) then return self.related[self.current % #self.related+1].select() end
    local step = pressed(string.byte("E")) and 1 or pressed(string.byte("Q")) and -1 or 0
    if step ~= 0 then
        if self.related and #self.groups == 1 then return self.related[(self.current-1+step) % #self.related+1].select() end
        if #self.groups == 1 then return self:scroll(step) end
        return self:filter((self.group - 1 + step) % #self.groups + 1)
    end
    local by = pressed(key.right) and 1 or pressed(key.left) and -1 or
               pressed(key.down) and self.columns or pressed(key.up) and -self.columns or 0
    if by ~= 0 then
        if not self.index or self.index < self.first or self.index >= self.first + self.capacity then
            return self:choose(self.first)
        end
        return self:choose((self.index + by - 1) % #self.ids + 1)
    end
    if x >= l.stage then
        local amount, fraction = math.modf(self.wheel - input.wheel())
        self.wheel = fraction
        if amount ~= 0 then self:scroll(amount) end
    end
end

return Picker
