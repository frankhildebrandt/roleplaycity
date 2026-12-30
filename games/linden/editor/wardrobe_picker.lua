local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Finishes = require("games.linden.editor.finishes")
local Garments = require("games.linden.editor.garment_groups")
local History = require("games.linden.editor.history")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Roles = require("games.linden.editor.roles")
local Pieces = require("games.linden.character.separates")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local Panel = require("games.linden.editor.wardrobe_panel")
local Picker = {layout = Panel.layout, draw = Panel.draw, wardrobe = true}
Picker.__index = Picker

-- Filter both the family row and its variants. A wardrobe never offers a shop-only article.
local function choices(entry, owned, arrangement)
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
    local families = arrangement or entry[4] == Fabrics.prints and Fabrics.families or Garments[entry[1]]
    if entry.groups then
        for _, f in ipairs(entry.groups) do group(f.name, f.ids) end
    elseif entry[4] == Fabrics.palette or entry[4] == Fabrics.custom then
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
    return self.role or Dressing.value(self.draft, self.catalogue.field)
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
    if self.role then return Roles.fit(look, id) end
    if tile then Pieces.unpack(look) end
    local field = self.catalogue.field
    if id == Dressing.value(look, field) then return look end
    Dressing.set(look, field, id)
    if not self.owned then Finishes.apply(look, field, id) end
    return look
end

-- Open the group that holds the current choice.
function Picker:locate()
    local selected = self:chosen()
    for i, group in ipairs(self.groups) do
        for _, id in ipairs(group.ids) do
            if id == selected then return self:filter(i) end
        end
    end
    self:filter(self.group or 1)
end

local function select(picker, id)
    picker.draft = picker:trial(id)
    if picker.role then picker.role = id end
    picker:locate()
end

-- Offer the same pieces by cut, by occasion and by brand. Colours only have their families.
local function arrangements(field)
    local list = {}
    for _, kind in ipairs({
        {name = "Schnitte", key = "cuts", groups = Garments[field]},
        {name = "Anlässe", key = "occasions", groups = Garments.occasions[field]},
        {name = "Marken", key = "brands", groups = Garments.collections[field]},
    }) do
        if kind.groups then list[#list + 1] = kind end
    end
    return #list > 1 and list or {}
end

function Picker.new(draft, entry, view, owned)
    local field, options = entry[1], entry[4]
    local place, title = Slots.entry(field), entry[2]
    if place then
        local section = Style[place.section]
        title = section.pieces and section.title .. " · " .. title
            or place.row == 1 and section.title or section.title .. " · " .. title
    end
    local self = setmetatable({
        source = Look.encode(draft), groups = choices(entry, owned), tiles = {}, wheel = 0,
        entry = entry, owned = owned, arrangements = arrangements(field), arrangement = "cuts",
        catalogue = {field = field, title = title, labels = entry[5] or options, view = entry.view or view},
        print = options == Fabrics.prints, motif = options == Fabrics.motifs,
        palette = entry[3] == "swatches" and options, empty = Ownership.empty(field),
    }, Picker)
    self.history = History.new(self.chosen, select)
    select(self, Dressing.value(draft, field))
    return self
end

-- Offer the other categories of the same place on the figure, such as hats next to animal heads.
function Picker:relate(editor)
    local slot = Slots.of(editor.section)
    self.related = {}
    for _, section in ipairs(slot) do
        local row = Style[section][1]
        if not editor.sheet or #editor.sheet:owned(row[1]) > 1 then
            self.related[#self.related + 1] = {name = Style[section].title, select = function() editor:kind(section) end}
            if section == editor.section then self.current = #self.related end
        end
    end
    if #self.related < 2 or not self.current then self.related = nil end
end

-- Change only the grouping. Keep the trial, history and previously purchased choices intact.
function Picker:arrange(key)
    for _, kind in ipairs(self.arrangements) do
        if kind.key == key then
            self.arrangement, self.groups, self.group = key, choices(self.entry, self.owned, kind.groups), nil
            return self:locate()
        end
    end
end

function Picker:status(id)
    if self.owned then return "Im Schrank" end
    if self.shop then
        if Ownership.has(self.shop, Dressing.slot(self.catalogue.field, id)) then return "Im Schrank" end
        return "Neu"
    end
end

-- A gallery trial keeps the personal draft through paging, undo and switches between collections.
function Picker.gallery(editor)
    local original = editor.role and editor.custom or editor.draft
    local self = setmetatable({
        source = Look.encode(original), groups = Roles.groups, tiles = {}, wheel = 0,
        catalogue = {title = "Outfits", labels = Roles.labels, view = "full"},
        role = editor.role or 0, empty = 0, arrangements = {}, before = editor.preview:framing(),
    }, Picker)
    self.history = History.new(self.chosen, select)
    select(self, self.role)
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
    for _, area in ipairs(l.arrangements) do
        if hit(area) then return self:arrange(area.key) end
    end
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
    if #self.arrangements > 0 and pressed(string.byte("M")) then
        for n, kind in ipairs(self.arrangements) do
            if kind.key == self.arrangement then return self:arrange(self.arrangements[n % #self.arrangements + 1].key) end
        end
    end
    if input.pressed(string.byte("R")) then return self:reset() end
    if self.related and pressed(key.tab) then return self.related[self.current % #self.related+1].select() end
    local step = pressed(string.byte("E")) and 1 or pressed(string.byte("Q")) and -1 or 0
    if step ~= 0 then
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
