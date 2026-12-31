local Catalog = require("games.linden.gestures.catalog")
local Dance = require("games.linden.gestures.dance")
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
    self.dancing = state.emote == Dance.id and (state.wave or 0) > 0
    self.active, self.index, self.column = true, self.dancing and Dance.id or 1, nil
    self.mx, self.my = nil, nil
end

function Gestures:close()
    self.active = false
end

local function choose(self, index)
    self:close()
    -- Preserve the intent shown when the menu opened, even if a newer snapshot has arrived.
    if index == Dance.id and self.dancing then return self.dispatch("dance:stop") end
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
    if index then self.index, self.column = index, nil end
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
    if self.active then draw(self, Layout.new()) end
end

return Gestures
