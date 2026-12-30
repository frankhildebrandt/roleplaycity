local Armwear = require("games.linden.character.armwear")
local Basics = require("games.linden.closet.basics")
local Closet = require("games.linden.closet")
local Kinds = require("games.linden.closet.kinds")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.editor.rack_panel")
local Piece = require("games.linden.closet.piece")
local Pieces = require("games.linden.character.separates")
local Rail = require("games.linden.editor.rail")
local Slots = require("games.linden.editor.slots")

-- A rail of finished pieces for the selected place. The closet, the shops and character creation only differ in
-- where their goods come from.
local Rack = {layout = Panel.layout, draw = Panel.draw}
Rack.__index = Rack

function Rack.new(editor, goods)
    local self = setmetatable({editor = editor, goods = goods, tiles = {}, wheel = 0, first = 1, place = 1}, Rack)
    self:visit(Slots.of(8))
    return self
end

local function sorted(goods, slot)
    local items = {}
    for _, kind in ipairs(Rail.kinds[slot]) do
        for _, piece in ipairs(goods) do
            if piece.content:sub(1, 1) == kind.symbol then
                items[#items + 1] = {kind = kind, content = piece.content, maker = piece.maker, name = piece.name,
                    price = piece.price, id = piece.id, season = piece.season}
            end
        end
    end
    return items
end

-- Read the goods again after a purchase, but keep the page.
function Rack:refresh()
    local goods = self.goods()
    if goods == self.source then return end
    self.source, self.items = goods, sorted(goods, self.slot)
    self.first = math.max(1, math.min(self.first, #self.items))
end

function Rack:count(slot)
    local count = 0
    for _, kind in ipairs(Rail.kinds[slot]) do
        for _, piece in ipairs(self.goods()) do
            if piece.content:sub(1, 1) == kind.symbol then count = count + 1 end
        end
    end
    return count
end

function Rack:places()
    return Rail.places(self.slot)
end

function Rack:key(kind)
    local place = self:places()[self.place]
    return place and place.key or kind.key
end

function Rack:wears(item)
    return Piece.worn(Pieces.view(self.editor.draft), item.kind, self:key(item.kind)) == item.content
end

-- Show the place with its first worn piece in view.
function Rack:visit(slot)
    self.slot, self.source, self.first, self.place = slot, nil, 1, 1
    local view = Pieces.view(self.editor.draft)
    for i, place in ipairs(self:places()) do
        if not Kinds.free(place.kind, view[place.key]) then self.place = i break end
    end
    self:refresh()
    for i, item in ipairs(self.items) do
        if self:wears(item) then self.first = i break end
    end
end

-- Call a worn piece by the name on its label. Several pieces on one place are only counted.
function Rack:title(slot)
    local view, title, count = Pieces.view(self.editor.draft), nil, 0
    for _, kind in ipairs(Rail.kinds[slot]) do
        for _, place in ipairs(kind.places) do
            local content = Piece.worn(view, kind, place)
            if content then
                local piece = Closet.owns(self.editor.closet or {}, content) or Closet.owns(self.goods(), content)
                title, count = piece and piece.name, count + 1
            end
        end
    end
    return count == 1 and title
end

function Rack:frame(item)
    local place = self:places()[self.place]
    local view = place and place.view or Rail.entry(item.kind).view
    if self.editor.preview.view ~= view then self.editor.preview:frame(view, self.editor.draft) end
end

-- A click puts a piece on. A second one takes it off again.
function Rack:toggle(item)
    local editor = self.editor
    editor.history:record(editor)
    editor.template, editor.custom = 1, nil
    if self:wears(item) then
        Piece.remove(editor.draft, item.kind, self:key(item.kind))
    else
        Piece.wear(editor.draft, item.content, self:key(item.kind))
        self:frame(item)
    end
end

-- Photograph each piece on a plain figure, so its picture stays the same whatever else is worn.
function Rack:trial(item)
    local look = Look.decode(Look.encode(self.editor.draft))
    Basics.strip(look)
    local key = item.kind.key
    if key == "coat" or key == "jacket" then look.top, look.topColor = 21, 19
    elseif key ~= "bra" and key ~= "swimTop" then look.vest, look.vestColor = 2, 19 end
    look.lower = 4
    Piece.wear(look, item.content, self:key(item.kind))
    return look
end

function Rack:photo(item)
    local place, entry = self:places()[self.place], Rail.entry(item.kind)
    return {
        tiles = self.tiles, trial = function() return self:trial(item) end,
        catalogue = {field = place and place.key or entry.field, view = place and place.view or entry.view},
    }
end

-- Sleeves can cover one arm or both, with bare or covered fingers.
function Rack:manners()
    local draft, list = self.editor.draft, {}
    if draft.armwear == 1 or self.slot ~= Slots.of(26) then return list end
    for i, name in ipairs(Armwear.sides) do list[#list + 1] = {field = "armSide", value = i, name = name} end
    for i, name in ipairs(Armwear.ends) do list[#list + 1] = {field = "armEnd", value = i, name = name} end
    return list
end

function Rack:scroll(by)
    self.first = math.max(1, math.min(self.first + by * self.capacity, #self.items))
end

function Rack:click(l, x, y)
    local function hit(area) return Layout.contains(area, x, y) end
    if hit(l.reset) then return self.editor:strip(self.slot) end
    if hit(l.previous) then return self:scroll(-1) end
    if hit(l.next) then return self:scroll(1) end
    for i, area in ipairs(l.places) do
        if hit(area) then
            self.place = i
            return
        end
    end
    for _, area in ipairs(l.manners) do
        if hit(area) then return self.editor:set(area.field, area.value) end
    end
    for i, area in ipairs(l.cards) do
        if hit(area) then return self:toggle(self.items[self.first + i - 1]) end
    end
end

local function pressed(k)
    return input.pressed(k) or input.repeated(k)
end

-- Walk along the rail with the arrow keys. The current piece is the one worn on this place.
function Rack:step(by)
    if #self.items == 0 then return end
    local at = by > 0 and 0 or 1
    for i, item in ipairs(self.items) do
        if self:wears(item) then at = i end
    end
    local index = (at + by - 1) % #self.items + 1
    if not self:wears(self.items[index]) then self:toggle(self.items[index]) end
    self.first = index
end

function Rack:control(l, x)
    if input.pressed(string.byte("R")) then return self.editor:strip(self.slot) end
    local by = pressed(key.right) and 1 or pressed(key.left) and -1 or
               pressed(key.down) and self.columns or pressed(key.up) and -self.columns or 0
    if by ~= 0 then return self:step(by) end
    if x >= l.stage then
        local amount, fraction = math.modf(self.wheel - input.wheel())
        self.wheel = fraction
        if amount ~= 0 then self:scroll(amount) end
    end
end

return Rack
