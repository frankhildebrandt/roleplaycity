local Area = require("games.linden.gestures.area")
local Gamepad = require("games.linden.gamepad")
local Catalog = require("games.linden.gestures.catalog")
local Layout = require("games.linden.gestures.layout")
local UI = require("games.linden.ui.panel")
local draw = require("games.linden.gestures.draw")
local Gestures = {}
Gestures.__index = Gestures

function Gestures.new(fonts, dispatch)
    return setmetatable({active = false, fonts = fonts, dispatch = dispatch}, Gestures)
end

function Gestures:open(me, players, world)
    local state = me.state or {}
    self.me, self.players, self.world = me, players or {}, world
    self.walk = Catalog.walk[state.walk] and state.walk or 1
    self.seat = Catalog.seat[state.legPose] and state.legPose or 1
    self.active, self.index, self.column = true, 1, nil
    self.mx, self.my = nil, nil
    self.area = Area.resume(self, Catalog.areas)
end

function Gestures:close()
    self.active, self.area, self.me, self.players, self.world = false, nil, nil, nil, nil
end

-- Return from a page to its button.
function Gestures:back()
    for i, page in ipairs(Catalog.areas) do
        if page == self.area.button then self.index, self.column = Catalog.before("area") + i, nil end
    end
    self.area = nil
end

-- Every choice closes the palette and sends one request.
function Gestures:choose(action)
    self:close()
    self.dispatch(action)
end

local function choose(self, index)
    local kind, id = Catalog.find(index)
    if kind == "area" then
        self.area = Area.open(self, Catalog.areas[id])
    else
        self:choose(kind .. ":" .. id)
    end
end

-- Jump to the first gesture, the current way of walking and the current way of sitting in turn.
local function nextGroup(self)
    local kind = Catalog.find(self.index)
    if kind == "emote" or kind == "area" then return Catalog.before("walk") + self.walk end
    if kind == "walk" then return Catalog.before("seat") + self.seat end
    return 1
end

local function navigate(code)
    return input.pressed(code) or input.repeated(code)
end

-- Ignore the cursor warp on release. Returns the position, a click and whether the mouse moved.
function Gestures:pointer()
    local x, y = input.position()
    local moved = self.mx and (x ~= self.mx or y ~= self.my)
    self.mx, self.my = x, y
    return x, y, input.clicked(0), moved
end

-- Keep keyboard focus until the mouse actually moves.
local function pointer(self)
    local x, y, click, moved = self:pointer()
    if not click and not moved then return end
    local layout = Layout.new()
    local index = Layout.itemAt(layout, x, y)
    if click then
        if index then return choose(self, index) end
        if UI.hit(layout.close, x, y) or not UI.hit(layout.panel, x, y) then return self:close() end
    end
    if index then self.index, self.column = index, nil end
end

-- The key that opens the palette also closes it from every page. In a menu RB stands for E.
local function opener(pressed)
    return pressed(string.byte("J")) or Gamepad.used() and pressed(string.byte("E"))
end

function Gestures:input()
    if not self.active or not window.focused() then return end
    local pressed = input.pressed
    if opener(pressed) then return self:close() end
    if self.area then return self.area:input(navigate) end
    if pressed(key.escape) or input.clicked(1) then return self:close() end
    if pressed(string.byte("G")) then return choose(self, 1) end
    pointer(self)
    if not self.active or self.area then return end
    if pressed(key.enter) or pressed(key.space) then return choose(self, self.index) end
    if pressed(key.tab) then
        self.index, self.column = nextGroup(self), nil
        return
    end
    local direction = navigate(key.up) and -1 or navigate(key.down) and 1
    if direction then
        self.index, self.column = Layout.vertical(self.index, direction, self.column)
    elseif navigate(key.left) then
        self.index, self.column = (self.index - 2) % Layout.count + 1, nil
    elseif navigate(key.right) then
        self.index, self.column = self.index % Layout.count + 1, nil
    end
end

function Gestures:render()
    if not self.active then return end
    if self.area then return self.area:render() end
    draw(self, Layout.new())
end

return Gestures
