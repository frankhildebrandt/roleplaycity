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
        actors = Actors.new(style.snap), camera = Camera.new(), scene = Scene.new(world, style, fonts), help = false,
    }, Client)
    self.dispatch = function(action) self:action(action) end
    self.hud = style.hud.new(fonts, self.dispatch)
    if style.map then self.map = style.map.new(fonts) end
    if style.editor then self.editor = style.editor.new(config, fonts) end
    return self
end

function Client:connect()
    if self.map then self.map:cancel() end
    self.voice:close()
    self.session = Session.new(self.game, self.config)
    self.actors = Actors.new(self.style.snap)
end

function Client:action(action)
    if action == "mute" then
        self.voice.muted = not self.voice.muted
    elseif action == "camera" then
        self.camera.first = not self.camera.first
    elseif action == "help" then
        self.help = not self.help
    elseif action == "map" and self.map then
        local me = self.session.players[self.session.id]
        if me then
            self.help = false
            self.map:open(me)
        end
    elseif action == "editor" and self.editor then
        local me = self.session.players[self.session.id]
        if me then
            self.help = false
            self.editor:open(me)
        end
    else
        self.session:action(action)
    end
end

function Client:poll(dt)
    local session = self.session
    session:poll(function(id, gain, packet)
        local speaker, listener = session.players[id], session.players[session.id]
        -- Voice and door snapshots travel on independent channels.
        self.world.open = session.open
        if self.game.voice and listener and self.game.voice.gain(self.world, speaker, listener) > 0 then
            self.voice:receive(speaker, listener, self.camera.yaw, gain, packet)
        end
    end)
    self.world.open = session.open
    self.actors:update(session.players, dt)
    if self.map and not session.players[session.id] then self.map:cancel() end
    if self.editor then self.editor:sync(session) end
    if session.closed then self.voice:close() end
    return self.actors.visible[session.id]
end

function Client:control(dt)
    local editing = self.editor and self.editor.active
    local mapping = self.map and self.map.active
    if not editing and not mapping and input.pressed(key.escape) then self.quit = true return end
    if self.session.closed then
        if input.pressed(key.enter) then self:connect() end
        return
    end
    local x, z, run, talk = 0, 0, false, false
    if editing then
        self.editor:control(dt)
        self.editor:sync(self.session)
    elseif mapping then
        self.map:control(dt, self.session.players[self.session.id], self.dispatch)
    else
        x, z, run, talk = self.style.controls(self.camera, dt, self.dispatch)
    end
    self.session:move(x, z, run)
    self.voice:capture(self.game.voice and talk and self.session.id ~= nil, function(frame) self.session:voice(frame) end)
    self.session.host:flush()
end

function Client:render(time, capture)
    self.voice:update(self.session.players)
    local player = self.actors.visible[self.session.id]
    local editing = self.editor and self.editor.active and player
    local mapping = self.map and self.map.active and player
    if editing then
        self.editor:render(self.scene.renderer, time)
    elseif mapping then
        window.begin()
        self.map:render(player, time)
    elseif player then
        for id, actor in pairs(self.actors.visible) do
            actor.level = self.voice:level(id ~= player.id and id or nil)
        end
        self.scene:update(player, self.actors.visible, time, capture ~= nil)
        local anchor
        if self.style.viewpoint then
            anchor = self.style.viewpoint(self.camera, self.session.players[player.id], self.scene.avatars[player.id])
        end
        self.camera:place(self.world, anchor or player)
        self.scene:render(player, self.actors.visible, self.camera, time)
    else
        window.begin()
    end
    if not editing and not mapping then self.hud:present(self.style.view(self)) end
    if capture then assert(window.screenshot(capture), "Could not write " .. capture) end
    window.finish()
end

function Client:close()
    self.voice:close()
    self.session:close("Beendet")
end

function Client.run(game, config)
    math.randomseed(os.time() + math.floor(clock.now() * 1e6))
    local client = Client.new(game, config)
    client:connect()
    local last = clock.now()
    while not client.quit and not window.closing() do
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
