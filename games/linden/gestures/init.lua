local Catalog = require("games.linden.gestures.catalog")
local Layout = require("games.linden.gestures.layout")
local UI = require("games.linden.ui.panel")
local draw = require("games.linden.gestures.draw")
local Partners = require("games.linden.partners.menu")
local Gestures = {}
Gestures.__index = Gestures

function Gestures.new(fonts, dispatch)
    return setmetatable({active = false, fonts = fonts, dispatch = dispatch}, Gestures)
end

function Gestures:open(me, session)
    local walk = me.state and me.state.walk
    self.walk = Catalog.walk[walk] and walk or 1
    self.active, self.index = true, 1
    self.session, self.pair = session and session.inbox and session.inbox.partners and session, nil
    self.mx, self.my = nil, nil
end

function Gestures:close()
    self.active, self.session, self.pair = false, nil, nil
end

local function choose(self, index)
    self:close()
    if index <= #Catalog.emote then
        self.dispatch("emote:" .. index)
    else
        self.dispatch("walk:" .. (index - #Catalog.emote))
    end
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
        if self.session and UI.hit(layout.pair, x, y) then return Partners.open(self) end
        if index then return choose(self, index) end
        if UI.hit(layout.close, x, y) or not UI.hit(layout.panel, x, y) then return self:close() end
    end
    self.index = index or self.index
end

function Gestures:input()
    if not self.active or not window.focused() then return end
    if self.pair then return Partners.input(self) end
    local pressed = input.pressed
    if self.session and pressed(string.byte("Z")) then return Partners.open(self) end
    if pressed(key.escape) or pressed(string.byte("J")) or input.clicked(1) then return self:close() end
    if pressed(string.byte("G")) then return choose(self, 1) end
    pointer(self)
    if not self.active or self.pair then return end
    if pressed(key.enter) or pressed(key.space) then return choose(self, self.index) end
    if pressed(key.tab) then
        self.index = self.index <= #Catalog.emote and #Catalog.emote + self.walk or 1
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
    if self.pair then return Partners.draw(self) end
    if self.active then draw(self, Layout.new()) end
end

return Gestures
