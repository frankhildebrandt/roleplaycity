local World = require("engine.world")
local Voice = require("engine.voice")
local Actors = require("engine.client.actors")
local Camera = require("engine.client.camera")
local Scene = require("engine.client.scene")
local Session = require("engine.client.session")
local Fonts = require("engine.client.fonts")
local Client = {}
Client.__index = Client

local function open(game, config)
    window.open(1280, 800, "RoleplayCity  ·  " .. game.title .. "  |  " .. config.name, config.hidden or false)
    window.limit(60)
    if config.slot ~= 0 then
        local x, y, w, h = window.monitor()
        local width = math.max(560, math.floor(w / 2) - 16)
        local height = math.max(420, math.min(800, math.floor(h) - 128, math.floor(w * 0.41)))
        window.resize(width, height)
        window.move(x + 8 + math.floor(w * (config.slot - 1) / 2), y + math.floor((h - height) / 2))
    end
end

function Client.new(game, config, devices)
    open(game, config)
    local fonts, world = Fonts.new(), World.new(game.layout)
    local style = require("games." .. game.id .. ".client")
    local self = setmetatable({
        game = game, config = config, style = style, voice = Voice.new(devices), world = world,
        actors = Actors.new(), camera = Camera.new(), scene = Scene.new(world, style, fonts), help = false,
    }, Client)
    self.dispatch = function(action) self:action(action) end
    self.hud = style.hud.new(fonts, self.dispatch)
    return self
end

function Client:connect()
    self.voice:close()
    self.session = Session.new(self.game, self.config)
    self.actors = Actors.new()
end

function Client:action(action)
    if action == "mute" then
        self.voice.muted = not self.voice.muted
    elseif action == "camera" then
        self.camera.first = not self.camera.first
    elseif action == "help" then
        self.help = not self.help
    else
        self.session:action(action)
    end
end

function Client:poll(dt)
    local session = self.session
    session:poll(function(id, gain, packet)
        local listener = session.players[session.id]
        if self.game.voice and listener then self.voice:receive(session.players[id], listener, self.camera.yaw, gain, packet) end
    end)
    self.world.open = session.open
    self.actors:update(session.players, dt)
    if session.closed then self.voice:close() end
    return self.actors.visible[session.id]
end

function Client:control(dt)
    if self.session.closed then
        if input.pressed(key.enter) then self:connect() end
        return
    end
    local x, z, run, talk = self.style.controls(self.camera, dt, self.dispatch)
    self.session:move(x, z, run)
    self.voice:capture(self.game.voice and talk and self.session.id ~= nil, function(frame) self.session:voice(frame) end)
    self.session.host:flush()
end

function Client:render(time, capture)
    self.voice:update(self.session.players)
    local player = self.actors.visible[self.session.id]
    if player then
        if self.style.viewpoint then self.style.viewpoint(self.camera, self.session.players[player.id]) end
        self.camera:place(self.world, player)
        self.scene:update(player, self.actors.visible, capture ~= nil)
        self.scene:render(player, self.actors.visible, self.camera, time)
    else
        window.begin()
    end
    self.hud:present(self.style.view(self))
    if capture then assert(window.screenshot(capture), "Could not write " .. capture) end
    window.finish()
end

function Client:close()
    self.voice:close()
    self.session:close("Beendet")
end

function Client.run(game, config)
    local client = Client.new(game, config)
    client:connect()
    local last = clock.now()
    while not window.closing() do
        local now = clock.now()
        local dt = math.min(now - last, 0.1)
        last = now
        client:poll(dt)
        client:control(dt)
        client:render(now)
    end
    client:close()
end

return Client
