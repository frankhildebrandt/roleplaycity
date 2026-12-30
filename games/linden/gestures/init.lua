local Catalog = require("games.linden.gestures.catalog")
local Layout = require("games.linden.gestures.layout")
local UI = require("games.linden.ui.panel")
local draw = require("games.linden.gestures.draw")
local Gestures = {}
Gestures.__index = Gestures

function Gestures.new(fonts, dispatch)
    return setmetatable({active = false, fonts = fonts, dispatch = dispatch}, Gestures)
end

function Gestures:open(me)
    local state = me.state or {}
    self.walk = Catalog.walk[state.walk] and state.walk or 1
    self.seat = Catalog.seat[state.legPose] and state.legPose or 1
    self.active, self.index = true, 1
    self.mx, self.my = nil, nil
end

function Gestures:close()
    self.active = false
end

local function choose(self, index)
    self:close()
    local kind, id = Catalog.find(index)
    self.dispatch(kind .. ":" .. id)
end

-- Jump to the first gesture, the current way of walking and the current way of sitting in turn.
local function nextGroup(self)
    local kind = Catalog.find(self.index)
    if kind == "emote" then return Catalog.before("walk") + self.walk end
    if kind == "walk" then return Catalog.before("seat") + self.seat end
    return 1
end

local function navigate(code)
    return input.pressed(code) or input.repeated(code)
end

-- Ignore the cursor warp on release and keep keyboard focus until the mouse actually moves.
local function pointer(self)
    local x, y = input.position()
    local click = input.clicked(0)
    local moved = self.mx and (x ~= self.mx or y ~= self.my)
    self.mx, self.my = x, y
    if not click and not moved then return end
    local layout = Layout.new()
    local index = Layout.itemAt(layout, x, y)
    if click then
        if index then return choose(self, index) end
        if UI.hit(layout.close, x, y) or not UI.hit(layout.panel, x, y) then return self:close() end
    end
    self.index = index or self.index
end

function Gestures:input()
    if not self.active or not window.focused() then return end
    local pressed = input.pressed
    if pressed(key.escape) or pressed(string.byte("J")) or input.clicked(1) then return self:close() end
    if pressed(string.byte("G")) then return choose(self, 1) end
    pointer(self)
    if not self.active then return end
    if pressed(key.enter) or pressed(key.space) then return choose(self, self.index) end
    if pressed(key.tab) then
        self.index = nextGroup(self)
        return
    end
    local step = 0
    if navigate(key.up) then step = -Layout.columns
    elseif navigate(key.down) then step = Layout.columns
    elseif navigate(key.left) then step = -1
    elseif navigate(key.right) then step = 1 end
    self.index = (self.index - 1 + step) % Layout.count + 1
end

function Gestures:render()
    if self.active then draw(self, Layout.new()) end
end

return Gestures
