local Camera = require("engine.client.camera")
local Game = require("games.linden")
local Hud = require("games.linden.hud")
local Protocol = require("engine.protocol")
local Draw = require("games.linden.admin.draw")
local Fixture = require("tests.admin.fixture")
local Input = {}
Input.__index = Input

function Input.new(store, database)
    local f, me, inbox, server = Fixture(store, database)
    local world, camera = f.sim.world, Camera.new()
    camera:place(world, me)
    world.environment = Game.environment.preview(8.5, 8672)
    local view = {me = me, inbox = inbox, world = world, camera = camera, location = Game.location(world, me)}
    local self = setmetatable({f=f, me=me, inbox=inbox, view=view, width=560, height=420, sent=0, time=0}, Input)
    local fonts = {}
    local font = {width = function(_, text, size) return #text*size*0.52 end}
    function font.draw(_, text, x, y, size)
        assert(x >= -1 and x + font:width(text,size) <= self.width + 1 and y >= 0 and y+size <= self.height+1, text)
        if not self.hud.device and y < self.height*0.6 then assert(x + font:width(text,size) < self.width/2, text) end
        self.labels[text] = true
    end
    fonts.serif, fonts.bold, fonts.body = font, font, font
    self.hud = Hud.new(fonts, function(data)
        assert(data:sub(1,10) == "app admin ", data)
        self.sent, self.last = self.sent+1, data
        f.sim.tick = f.sim.tick+15
        if not self.hold then server:receive(me.id, Protocol.events, data) end
    end)
    self.saved = {input, overlay, window.size, window.focused, window.copy}
    window.size = function() return self.width, self.height end
    window.focused = function() return not self.event.blur end
    window.copy = function(text) self.copied = text end
    overlay = {rect = function(x, y, w, h, r, color)
        assert(x >= 0 and y >= 0 and x+w <= self.width+1 and y+h <= self.height+1 and color)
    end}
    input = {
        pressed = function(k) return k == self.event.key end, repeated = function() return false end,
        down = function(k) return self.event.down and self.event.down[k] end,
        mouse = function() return false end, delta = function() return 0, 0 end,
        position = function() return self.event.x or 0, self.event.y or 0 end,
        clicked = function(button) return button == 0 and self.event.x ~= nil end,
        command = function() return false end, wheel = function() return self.event.wheel or 0 end,
        codepoint = function() return self.event.text and table.remove(self.event.text, 1) or 0 end,
    }
    return self
end

function Input:step(event)
    self.event, self.labels, self.time = event or {}, {}, self.time + 1/60
    self.consumed = self.hud:control(self.view, 1/60)
    self.hud:present(self.view, self.time)
    self.menu = self.hud.admin
    self.layout = self.menu and Draw.layout(self.menu, self.inbox.admin)
end

function Input:key(k) self:step({key=k}) end
function Input:click(r) self:step({x=r.cx, y=r.cy}) end
function Input:row(i) self:click(self.layout.rows[i]) end
function Input:tab(i) self:click(self.layout.tabs[i]) end
function Input:type(text) self:step({text={text:byte(1,-1)}}) end

function Input:close()
    input, overlay, window.size, window.focused, window.copy = unpack(self.saved)
end

return Input
