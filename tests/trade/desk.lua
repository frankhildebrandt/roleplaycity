-- The running client of "ben" with "ida" in front of him. Keys and clicks go the way they do in the game, and the real server
-- answers. Nothing is drawn, but every text has to stay inside of the window.
local Client = require("engine.client")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Scene = require("tests.trade.scene")
local Voice = require("engine.voice")
local Window = require("games.linden.trade.window")
local Desk = {}
Desk.__index = Desk
local function noop() end
local function no() return false end
local originals = {input = input, overlay = overlay, now = clock.now, size = window.size, focused = window.focused}
local font = {}

function font:width(text, px) return #text:gsub("[\128-\191]", "") * px * .52 end

local function connect(self)
    local ben, sim = self.s.ben, self.s.sim
    local session = {game = Game, id = ben.id, managed = true, inbox = self.inbox, host = {flush = noop}, world = sim.world,
        players = {}, profile = Game.characters.parse(Game.characters.packet(ben, "ready")), move = noop}
    function session.action(_, data)
        self.sent[#self.sent + 1] = data
        self.s.sim.service:receive(ben, data:gsub("^app ", "", 1))
    end
    return session
end

function Desk.new()
    local self = setmetatable({
        s = Scene.new(), event = {}, labels = {}, sent = {}, time = 100, width = 1280, height = 800,
    }, Desk)
    self.inbox = self.s.f.inbox[self.s.ben.id]
    self.s:face(self.s.ben, self.s.ida)
    clock.now = function() return self.time end
    window.size = function() return self.width, self.height end
    window.focused = function() return true end
    input = {
        pressed = function(code) return code == self.event.key end, repeated = no, down = no,
        clicked = function(button) return button == (self.event.button or 0) and self.event.x ~= nil and not self.event.move end,
        mouse = function(button) return button == 0 and self.event.hold end, delta = function() return 0, 0 end,
        wheel = function() return 0 end, position = function() return self.event.x or 0, self.event.y or 0 end, command = no,
        codepoint = function() return self.event.text and table.remove(self.event.text, 1) or 0 end,
    }
    overlay = setmetatable({}, {__index = function() return noop end})
    function font.draw(_, text, x, y, px)
        self.labels[text] = true
        assert(x >= -1 and x + font:width(text, px) <= self.width + 1 and y >= 0 and y + px <= self.height + 1, text)
    end
    local style, fonts = require("games.linden.client"), {serif = font, body = font, bold = font}
    self.session = connect(self)
    self.client = setmetatable({
        style = style, game = Game, session = self.session, world = self.s.sim.world, config = {},
        voice = Voice.new(require("tests.devices").new(7)), camera = require("engine.client.camera").new(),
        editor = style.editor.new({name = "Ben", hidden = true}, fonts),
    }, Client)
    self.client.dispatch = function(action) self.client:action(action) end
    self.client.hud = style.hud.new(fonts, self.client.dispatch)
    self.client.gestures = style.gestures.new(fonts, self.client.dispatch)
    self.editor = self.client.editor
    self:step()
    return self
end

-- One frame with this input after the given seconds.
function Desk:step(event, seconds)
    self.event, self.labels = event or {}, {}
    self.time = self.time + (seconds or 0.5)
    self.s:run(seconds or 0.5)
    self.session.players = Protocol.readSnapshot(Protocol.snapshot(self.s.sim, self.s.ben), Game).players
    self.editor:sync(self.session)
    self.client:control(1 / 60)
    self:draw()
end

function Desk:draw()
    if self.editor.inventory then self.editor.inventory:draw() end
    self.client.hud:notice(self.inbox, self.editor.active and self.editor, self.session.players[self.session.id])
end

function Desk:press(code) self:step({key = type(code) == "string" and code:byte() or code}) end
function Desk:click(area, button) self:step({x = area.cx, y = area.cy, button = button}) end
function Desk:type(text) self:step({text = {text:byte(1, -1)}}) end
function Desk:ui() return self.editor.inventory end
function Desk:layout() return self:ui():layout() end

function Desk:table()
    local ui = self:ui()
    return ui and getmetatable(ui) == Window and ui or nil
end

function Desk:drag(source, target)
    self:step({x = source.cx, y = source.cy, hold = true})
    self:step({x = target.cx, y = target.cy, hold = true, move = true})
    self:step({x = target.cx, y = target.cy, move = true})
end

-- The field of the open bag with this article.
function Desk:field(id)
    for _, cell in ipairs(self:layout().group.cells) do if cell.id == id then return cell end end
end

-- Choose an entry of the open menu by the beginning of its name.
function Desk:choose(name)
    local Menu, menu = require("games.linden.economy.ui.menu"), self:ui().menu
    for i, choice in ipairs(menu.choices) do
        if choice.name:sub(1, #name) == name then return self:click(Menu.layout(self:ui(), self:layout()).rows[i]) end
    end
    error("No entry " .. name)
end

function Desk:offers(name)
    for _, choice in ipairs(self:ui().menu.choices) do if choice.name:sub(1, #name) == name then return true end end
    return false
end

-- Whether a text with this part is on the screen.
function Desk:reads(part)
    for text in pairs(self.labels) do if text:find(part, 1, true) then return true end end
    return false
end

-- Everything on the screen in a fixed order, to compare two moments.
function Desk:screen()
    local list = {}
    for text in pairs(self.labels) do list[#list + 1] = text end
    table.sort(list)
    return table.concat(list, "\n")
end

-- The last request that went out, without the prefix.
function Desk:last() return (self.sent[#self.sent] or ""):gsub("^app ", "", 1) end

-- Both stand in front of each other with nothing but these goods, and no pause is left over from before.
function Desk:stock(mine, hers)
    self.s:stock(self.s.ben, mine)
    self.s:stock(self.s.ida, hers or {})
    self.s.ben.nextTrade, self.s.ida.nextTrade, self.s.ben.nextSlip = nil, nil, nil
end

-- What "ida" asks the server for.
function Desk:ida(message)
    self.s.sim.service:receive(self.s.ida, message)
end

function Desk:close()
    input, overlay, clock.now = originals.input, originals.overlay, originals.now
    window.size, window.focused = originals.size, originals.focused
    self.s:close()
end

return Desk
