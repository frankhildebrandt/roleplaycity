local Actors = require("engine.client.actors")
local Camera = require("engine.client.camera")
local Client = require("engine.client")
local Devices = require("tests.devices")
local Game = require("games.linden")
local Preview = require("games.linden.editor.preview")
local Stage = require("games.linden.vehicles.workshop.stage")
local Tiles = require("games.linden.editor.wardrobe_tiles")
local Voice = require("engine.voice")
-- The client of one player from a crowd, without a window. It takes every key and click and draws every screen onto a
-- canvas that keeps nothing. Time only passes from one input to the next.
local Screen = {width = 1280, height = 800}
Screen.__index = Screen

local function nothing() end
local canvas = setmetatable({}, {__index = function() return nothing end})
local font = {draw = nothing}
function font.width(_, text, size) return #text * size * 0.52 end

-- Stand in for everything that needs a window, a graphics card or a hand.
function Screen:install()
    local now = clock.now()
    Preview.draw, Stage.render, Tiles.draw = nothing, nothing, nothing
    clock.now = function() return now + self.time end
    overlay = setmetatable({Tiles = {new = function() return canvas end}}, {__index = canvas})
    window.size = function() return self.width, self.height end
    window.focused = function() return true end
    links = {visit = function() return "opened" end}
    for _, name in ipairs({"begin", "finish", "limit", "copy", "resize"}) do window[name] = nothing end
    input.pressed = function(code) return code == self.event.key end
    input.down = function(code) return code == self.event.hold or code == self.walking end
    input.repeated = function() return false end
    input.clicked = function(button) return self.event.x ~= nil and button == (self.event.button or 0) end
    input.mouse = function(button) return button == 0 and self.event.drag or false end
    input.position = function() return self.event.x or 0, self.event.y or 0 end
    input.delta = function() return 0, 0 end
    input.wheel = function() return self.event.wheel or 0 end
    input.command = function() return false end
    input.codepoint = function() return self.event.text and table.remove(self.event.text, 1) or 0 end
end

function Screen.new(crowd)
    local self = setmetatable({crowd = crowd, time = 0, event = {}}, Screen)
    self:install()
    local style = setmetatable({viewpoint = false}, {__index = require("games.linden.client")})
    local world, config = crowd.sim.world, {name = "Figur1", slot = 0, hidden = true}
    local fonts = {body = font, bold = font, serif = font, sheets = {}}
    local client = setmetatable({
        game = Game, config = config, style = style, fonts = fonts, world = world,
        voice = Voice.new(Devices.new(11)), actors = Actors.new(style.snap), camera = Camera.new(),
        scene = {avatars = {}, tiles = {}, renderer = canvas, update = nothing, fit = nothing, render = nothing, configure = nothing},
    }, Client)
    client.dispatch = function(action) client:action(action) end
    client.hud = style.hud.new(fonts, client.dispatch, config)
    client.settings = style.settings.new(config, fonts)
    client.gestures = style.gestures.new(fonts, client.dispatch)
    client.editor = style.editor.new(config, fonts)
    client.pause = style.pause.new(fonts, client.dispatch)
    client.session = {
        id = 1, count = #crowd.players, managed = true, game = Game, world = world, players = crowd.players, inbox = crowd.inboxes[1],
        host = {flush = nothing}, voice = nothing, action = function(_, action) crowd:ask(1, action) end,
        move = function(_, x, z, run, control)
            crowd.sim:input(crowd.players[1], {x = x, z = z, run = run, control = control})
        end,
    }
    client.session.inbox:enter(world)
    self.client = client
    return self
end

-- What the player has open, or nothing.
function Screen:open()
    local client = self.client
    local editor, hud = client.editor, client.hud
    if client.session.inbox.paused then return "asleep" end
    if client.settings.active then return "settings" end
    if client.gestures.active then return "gestures" end
    if editor.active then return editor.inventory and "pockets" or editor.sheet and "sheet" or "editor" end
    return hud.admin and "admin" or hud.app or client.pause.page
end

-- One frame with this input.
function Screen:step(event)
    local client = self.client
    self.event, self.time = event or {}, self.time + 0.1
    client.session.profile = self.crowd.profiles[1]
    client.quit = nil
    client.editor:sync(client.session)
    client:control(1 / 60)
    self.event = {}
    client.actors:update(client.session.players, 0.1)
    client:render(self.time)
end

return Screen
