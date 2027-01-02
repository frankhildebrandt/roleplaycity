-- A game master at the keyboard. Every request reaches the real service, and nothing may be drawn outside the window.
local Camera = require("engine.client.camera")
local Fixture = require("tests.admin.fixture")
local Game = require("games.linden")
local Hud = require("games.linden.hud")
local Layout = require("games.linden.gamemaster.layout")
local Protocol = require("engine.protocol")
local Text = require("games.linden.social.text")
local Input = {}
Input.__index = Input

-- Only the menu has to fit. The phone slides in from outside the window.
local function inside(self, x, y, w, h, what)
    if self.hud.device ~= "gamemaster" then return end
    assert(x >= -1 and y >= -1 and x + w <= self.width + 1 and y + h <= self.height + 1, what)
end

local function font(self)
    local face = {width = function(_, text, size) return Text.length(text) * size * 0.56 end}
    function face.draw(_, text, x, y, size)
        inside(self, x, y, face:width(text, size), size, text)
        assert(size >= 8 or self.hud.device ~= "gamemaster", text)
        self.labels[#self.labels + 1] = text
    end
    return face
end

-- The client exchanges phone and figure at the same moments as the connection does.
local function follow(self)
    local f = self.f
    f.sim.introduce = function(id, status)
        f.inbox[id] = f.inbox[id]:follow(status)
        if id ~= self.view.me.id then return end
        self.view.inbox, self.view.me = f.inbox[id], f.sim.players[id]
        self.hud:reset()
    end
end

function Input.new()
    local f, me, inbox, server = Fixture()
    local world, camera = f.sim.world, Camera.new()
    camera:place(world, me)
    world.environment = Game.environment.preview(8.5, 8672)
    local view = {me = me, inbox = inbox, world = world, camera = camera, location = Game.location(world, me)}
    local self = setmetatable({f = f, server = server, view = view, width = 560, height = 420, sent = {}, time = 0,
                               event = {}, labels = {}}, Input)
    local face = font(self)
    self.hud = Hud.new({serif = face, bold = face, body = face}, function(data)
        if data:sub(1, 11) == "app direct " then self.sent[#self.sent + 1] = data:sub(12) end
        f.sim.tick = f.sim.tick + (self.hurry and 1 or 30)
        if not self.hold then server:receive(view.me.id, Protocol.events, data) end
    end)
    f.sim.environment = Game.environment.new()
    follow(self)
    self.saved = {input, overlay, window.size, window.focused}
    window.size = function() return self.width, self.height end
    window.focused = function() return not self.event.blur end
    local function line(x, y, a, b)
        inside(self, math.min(x, a), math.min(y, b), math.abs(x - a), math.abs(y - b), "line")
    end
    overlay = setmetatable({rect = function(x, y, w, h) inside(self, x, y, w, h, "rect") end, line = line},
        {__index = function() return function() end end})
    input = {
        pressed = function(code) return code == self.event.key end, repeated = function() return false end,
        down = function(code) return code == key.shift and self.event.shift or false end,
        mouse = function() return false end, delta = function() return 0, 0 end,
        position = function() return self.event.x or 0, self.event.y or 0 end,
        clicked = function(button) return button == 0 and self.event.click or false end,
        command = function() return false end, wheel = function() return self.event.wheel or 0 end,
        codepoint = function() return self.event.text and table.remove(self.event.text, 1) or 0 end,
    }
    return self
end

-- One frame of the client.
function Input:step(event)
    self.event, self.labels, self.time = event or {}, {}, self.time + 1 / 60
    self.consumed = self.hud:control(self.view, 1 / 60)
    self.event = {blur = self.event.blur}
    self.hud:present(self.view, self.time)
    self.menu = self.hud.device == "gamemaster" and self.hud.counter or nil
    self.layout = self.menu and Layout.of(self.menu.page, self.menu.at, #self.menu.tabs)
end

function Input:key(code) self:step({key = code}) end

function Input:letter(letter) self:key(string.byte(letter)) end

-- Every letter is pressed as a key and arrives as text, as in the window.
function Input:type(text)
    local i = 1
    while i <= #text do
        local first, second = text:byte(i, i + 1)
        local code = first < 128 and first or (first - 192) * 64 + second - 128
        self:step({key = first < 128 and text:sub(i, i):upper():byte() or nil, text = {code}})
        i = i + (first < 128 and 1 or 2)
    end
end

function Input:click(area) self:step({click = true, x = area.cx, y = area.cy}) end

function Input:tab(index) self:click(self.layout.tabs[index]) end

function Input:row(index)
    for _, cell in ipairs(self.layout.cells) do
        if cell.at == index then return self:step({click = true, x = cell.x + 4, y = cell.cy}) end
    end
    error("Row " .. index .. " is on another page")
end

-- Turn the choice of a row until it shows this label.
function Input:choose(index, label)
    self:row(index)
    local row = self.menu.page.rows[index]
    for _ = 1, #row.list do
        if row.list[row.at][2] == label then return self:step() end
        self:key(key.right)
    end
    error("No choice " .. label)
end

function Input:shows(text)
    for _, label in ipairs(self.labels) do if label:find(text, 1, true) then return true end end
    return false
end

function Input:last() return self.sent[#self.sent] end

function Input:close()
    input, overlay, window.size, window.focused = unpack(self.saved)
end

return Input
