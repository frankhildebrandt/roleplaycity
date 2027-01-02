local Layout = require("games.linden.gestures.area.layout")
local Palette = require("games.linden.gestures.layout")
local Scroll = require("games.linden.gestures.area.scroll")
local UI = require("games.linden.ui.panel")
local draw = require("games.linden.gestures.area.draw")
local typed = require("games.linden.ui.typed")

-- A page behind one button of the palette, for anything with more entries than the palette has room for. It reads
--   label, note                    title and the line shown while nothing runs
--   groups[i].label                groups, each a list of entries, and both lists may scroll
--   groups[i][k]                   {label, note, action} with the request to the server
--   current(me)                    group and entry in effect, if any
--   stop, leave                    optional request and words for ending the entry in effect
--   start                          optional word for choosing an entry
--   refuse(me, group, players, entry, world)
--                                  optional reason why an entry of the group is not possible here
--   view(me)                       optional page to show instead, if the choice depends on the figure
local Area = {}
Area.__index = Area

-- Bring the group and the entry in focus into view.
local function reveal(self)
    local groups, scroll = self.page.groups, self.scroll
    scroll.groups = Scroll.reveal(scroll.groups, self.group, #groups, Layout.rows)
    scroll.items = Scroll.reveal(scroll.items, self.item, #groups[self.group], Layout.entries)
end

function Area.open(menu, page)
    local self = setmetatable({menu = menu, button = page, page = page.view and page.view(menu.me) or page}, Area)
    self.running, self.entry = self.page.current(menu.me)
    self.group, self.item = self.running or 1, self.entry or 1
    self.entries, self.scroll, self.wheel = self.running ~= nil, {groups = 0, items = 0}, 0
    reveal(self)
    return self
end

-- Open straight away with the running entry in focus, so the next one is a single step away.
function Area.resume(menu, pages)
    for _, page in ipairs(pages) do
        if page.stop and page.current(menu.me) then return Area.open(menu, page) end
    end
end

function Area:layout()
    return Layout.new(Palette.new(), self.page, self.group, self.scroll)
end

-- Why an entry is not possible, by default the one in focus.
function Area:refused(item)
    local page, menu = self.page, self.menu
    return page.refuse and page.refuse(menu.me, self.group, menu.players, item or self.item, menu.world)
end

function Area:runs(item)
    return self.running == self.group and self.entry == item
end

-- The entry in effect ends with the same key that starts the others.
local function choose(self, item)
    self.entries, self.item = true, item
    if self:runs(item) and self.page.stop then return self.menu:choose(self.page.stop) end
    if not self:refused() then self.menu:choose(self.page.groups[self.group][item].action) end
end

local function show(self, group, entries)
    self.group, self.item, self.entries = group, self.running == group and self.entry or 1, entries
    self.scroll.items = 0
    reveal(self)
end

-- The list behind a column and how many of its rows fit.
local function listed(self, name)
    local groups = self.page.groups
    if name == "groups" then return #groups, Layout.rows end
    return #groups[self.group], Layout.entries
end

-- The wheel and the right stick move the list under the pointer, otherwise the one in focus. An entry in focus stays in
-- view, so Enter never starts anything hidden.
local function wheel(self)
    local rows, rest = math.modf(self.wheel - input.wheel())
    self.wheel = rest
    if rows == 0 then return end
    local columns, x, y = self:layout().columns, input.position()
    local name = UI.hit(columns.groups, x, y) and "groups" or UI.hit(columns.items, x, y) and "items"
        or self.entries and "items" or "groups"
    self.scroll[name] = Scroll.clamp(self.scroll[name] + rows, listed(self, name))
    local first = self.scroll.items
    if self.entries then self.item = math.max(first + 1, math.min(first + Layout.entries, self.item)) end
end

-- A click on a bar shows that part of its list. Returns whether it hit one.
local function jump(self, l, x, y)
    for name, track in pairs(l.bars) do
        if UI.hit(track, x, y) then
            self.scroll[name] = Scroll.at(track, y, listed(self, name))
            return true
        end
    end
end

-- Keep the keyboard focus until the mouse actually moves. A group only changes on a click, so the way over to its
-- entries does not lead through the others.
local function pointer(self)
    local x, y, click, moved = self.menu:pointer()
    if not click and not moved then return end
    local l = self:layout()
    local item = Layout.find(l.items, x, y)
    if not click then
        if item then self.item, self.entries = item, true end
        return
    end
    if jump(self, l, x, y) then return end
    if item then return choose(self, item) end
    local group = Layout.find(l.groups, x, y)
    if group then return show(self, group, false) end
    if UI.hit(l.back, x, y) then return self.menu:back() end
    if UI.hit(l.close, x, y) or not UI.hit(l.panel, x, y) then self.menu:close() end
end

local function move(self, direction)
    local groups = self.page.groups
    if self.entries then
        self.item = (self.item - 1 + direction) % #groups[self.group] + 1
        reveal(self)
    else
        show(self, (self.group - 1 + direction) % #groups + 1, false)
    end
end

function Area:input()
    local pressed = input.pressed
    if pressed(key.escape) or input.clicked(1) then return self.menu:back() end
    wheel(self)
    pointer(self)
    if self.menu.area ~= self or not self.menu.active then return end
    if pressed(key.enter) or pressed(key.space) then
        if self.entries then return choose(self, self.item) end
        self.entries = true
    elseif pressed(key.tab) then
        show(self, self.group % #self.page.groups + 1, self.entries)
    elseif typed(key.up) then
        move(self, -1)
    elseif typed(key.down) then
        move(self, 1)
    elseif typed(key.left) then
        self.entries = false
    elseif typed(key.right) then
        self.entries = true
    end
end

function Area:render()
    draw(self, self:layout())
end

return Area
