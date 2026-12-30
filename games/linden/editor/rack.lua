local Armwear = require("games.linden.character.armwear")
local Basics = require("games.linden.closet.basics")
local Closet = require("games.linden.closet")
local Collection = require("games.linden.character.collection")
local Dressing = require("games.linden.editor.dressing")
local Kinds = require("games.linden.closet.kinds")
local Layout = require("games.linden.editor.layout")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.editor.rack_panel")
local Piece = require("games.linden.closet.piece")
local Pieces = require("games.linden.character.separates")
local Rail = require("games.linden.editor.rail")
local Sets = require("games.linden.closet.sets")
local Slots = require("games.linden.editor.slots")

-- A rail of finished pieces for the selected place. The closet, the shops and character creation only differ in
-- where their goods come from. An item is one piece or, in some shops, a whole set. Its parts are worn together.
local Rack = {layout = Panel.layout, draw = Panel.draw}
Rack.__index = Rack

function Rack.new(editor, goods, sets)
    local self = setmetatable({editor = editor, goods = goods, sets = sets, tiles = {}, wheel = 0, first = 1, place = 1}, Rack)
    self:visit(Slots.of(8))
    if editor.mode == "shop" and #self.items == 0 then
        local first = goods()[1]
        if first then self:visit(Rail.entry(first.kind).slot) end
    end
    return self
end

local function sorted(goods, slot)
    local items = {}
    for _, kind in ipairs(Rail.kinds[slot]) do
        for _, piece in ipairs(goods) do
            if piece.content:sub(1, 1) == kind.symbol then
                local item = {kind = kind, content = piece.content, maker = piece.maker, name = piece.name,
                    price = piece.price, id = piece.id, season = piece.season}
                item.parts = {item}
                items[#items + 1] = item
            end
        end
    end
    return items
end

local function outfits(sets)
    local items = {}
    for i, set in ipairs(sets) do
        items[i] = {set = set, content = set.id, maker = set.maker, name = set.name, parts = set.articles}
    end
    return items
end

-- Read the goods again after a purchase, but keep the page.
function Rack:refresh()
    local goods = self.goods()
    if goods == self.source then return end
    self.source, self.items = goods, self.open and outfits(self.sets) or sorted(goods, self.slot)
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
    return self.open and {} or Rail.places(self.slot)
end

function Rack:heading()
    return self.open and "Sets" or self.slot.name
end

-- Switch between the single pieces of a place and the complete outfits of the shop.
function Rack:browse()
    if self.open or not self.sets then return self:visit(self.slot) end
    self.open, self.source, self.first = true, nil, 1
    self:refresh()
end

-- What the customer still has to pay for an item, or nil once all of it hangs in the closet.
function Rack:price(item)
    if item.set then
        local missing, price = Sets.quote(item.set, self.editor.closet or {})
        return #missing > 0 and price or nil
    end
    return not self.editor:owns(item.content) and item.price or nil
end

function Rack:key(kind)
    local place = self:places()[self.place]
    return place and place.key or kind.key
end

function Rack:wears(item)
    local view = Pieces.view(self.editor.draft)
    for _, part in ipairs(item.parts) do
        if Piece.worn(view, part.kind, self:key(part.kind)) ~= part.content then return false end
    end
    return true
end

-- Show the place with its first worn piece in view.
function Rack:visit(slot)
    self.slot, self.source, self.first, self.place, self.open = slot, nil, 1, 1, false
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
    local view = item.set and "full" or place and place.view or Rail.entry(item.kind).view
    if self.editor.preview.view ~= view then self.editor.preview:frame(view, self.editor.draft) end
end

-- A click puts an item on. A second one takes it off again.
function Rack:toggle(item)
    local editor = self.editor
    editor.history:record(editor)
    editor.template, editor.custom = 1, nil
    local worn = self:wears(item)
    for _, part in ipairs(item.parts) do
        if worn then Piece.remove(editor.draft, part.kind, self:key(part.kind))
        else Piece.wear(editor.draft, part.content, self:key(part.kind)) end
    end
    if not worn then self:frame(item) end
end

-- Underline a single piece with plain basics. A set brings everything it needs.
local function underline(look, key)
    if key == "coat" or key == "jacket" then look.top, look.topColor = 21, 19
    elseif key ~= "bra" and key ~= "swimTop" then look.vest, look.vestColor = 2, 19 end
    look.lower = 4
end

-- Photograph each item on a plain figure, so its picture stays the same whatever else is worn.
function Rack:trial(item)
    local look = Look.decode(Look.encode(self.editor.draft))
    Basics.strip(look)
    if not item.set then underline(look, item.kind.key) end
    for _, part in ipairs(item.parts) do Piece.wear(look, part.content, self:key(part.kind)) end
    return look
end

function Rack:photo(item)
    local place, entry = self:places()[self.place], item.set and {field = "set", view = "full"} or Rail.entry(item.kind)
    return {
        tiles = self.tiles, trial = function() return self:trial(item) end,
        catalogue = {field = place and place.key or entry.field, view = place and place.view or entry.view},
    }
end

-- Fit is how a piece is worn. Changing it never orders another piece or alters its fabric.
local function cycle(draft, field, title)
    if not Dressing.available(draft, field) then return end
    local choices, value = Collection.labels[field], draft[field]
    return {field = field, value = value % #choices + 1, name = title .. " · " .. choices[value]}
end

function Rack:manners()
    local draft, list = self.editor.draft, {}
    if self.open then return list end
    if self.slot == Slots.of(12) then
        return {cycle(draft, "braLift", "Halt"), cycle(draft, "braGather", "Form")}
    end
    if self.slot == Slots.of(8) then return {cycle(draft, "corsetFit", "Schnürung")} end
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
    if hit(l.reset) and not self.open then return self.editor:strip(self.slot) end
    if l.sets and hit(l.sets) then return self:browse() end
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
    if self.sets and input.pressed(string.byte("G")) then return self:browse() end
    if input.pressed(string.byte("R")) and not self.open then return self.editor:strip(self.slot) end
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
