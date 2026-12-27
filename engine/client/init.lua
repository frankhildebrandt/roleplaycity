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
        actors = Actors.new(style.snap), camera = Camera.new(), scene = Scene.new(world, style, fonts),
    }, Client)
    self.dispatch = function(action) self:action(action) end
    self.hud = style.hud.new(fonts, self.dispatch)
    if style.editor then self.editor = style.editor.new(config, fonts) end
    return self
end

function Client:connect()
    if self.hud.reset then self.hud:reset() end
    self.voice:close()
    self.session = Session.new(self.game, self.config)
    self.actors = Actors.new(self.style.snap)
end

function Client:action(action)
    if action == "mute" then
        self.voice.muted = not self.voice.muted
    elseif action == "camera" then
        self.camera.first = not self.camera.first
    elseif self.hud and self.hud.screens and self.hud.screens[action] then
        if self.session.players[self.session.id] then self.hud:launch(action, self.style.view(self)) end
    elseif action == "editor" and self.editor then
        local me = self.session.players[self.session.id]
        if me then
            if self.hud and self.hud.dismiss then self.hud:dismiss() end
            self.editor:open(me)
        end
    else
        self.session:action(action)
    end
end

function Client:poll(dt)
    local session = self.session
    session:poll(function(id, gain, packet, line)
        if line then return self.voice:direct(line, packet) end
        local speaker, listener = session.players[id], session.players[session.id]
        -- Voice and door snapshots travel on independent channels.
        self.world.open = session.open
        if self.game.voice and listener and self.game.voice.gain(self.world, speaker, listener) > 0 then
            self.voice:receive(speaker, listener, self.camera.yaw, gain, packet)
        end
    end)
    self.world.open = session.open
    self.world.environment = session.environment and session.environment:at(clock.now())
    self.actors:update(session.players, dt)
    if self.editor then self.editor:sync(session) end
    if session.closed then self.voice:close() end
    return self.actors.visible[session.id]
end

-- Require a fresh press after typing, losing focus or changing the destination of speech.
function Client:transmit(talk)
    local session = self.session
    local line = session.inbox and session.inbox.line
    local held = self.style.pushToTalk and self.style.pushToTalk()
    if not held then
        self.blocked = false
    elseif not talk or (self.held and self.line ~= line) then
        self.blocked = true
    end
    self.held, self.line = held, line
    local active = self.game.voice and session.id and talk and not self.blocked
    self.voice:capture(active, function(frame) session:voice(frame) end)
end

function Client:control(dt)
    local editing = self.editor and self.editor.active
    if self.session.closed then
        if input.pressed(key.escape) then self.quit = true
        elseif input.pressed(key.enter) then self:connect() end
        return
    end
    local x, z, run, talk = 0, 0, false, false
    if editing then
        self.editor:control(dt)
        self.editor:sync(self.session)
    else
        local consumed
        if self.hud and self.hud.control then
            consumed, talk = self.hud:control(self.style.view(self), dt)
        end
        if not consumed then
            if input.pressed(key.escape) then self.quit = true return end
            x, z, run, talk = self.style.controls(self.camera, dt, self.dispatch)
        end
    end
    self.session:move(x, z, run)
    self:transmit(talk)
    self.session.host:flush()
end

function Client:render(time, capture)
    local inbox = self.session.inbox
    self.voice:update(self.session.players, inbox and inbox.line)
    local player = self.actors.visible[self.session.id]
    local editing = self.editor and self.editor.active and player
    if editing then
        self.editor:render(self.scene.renderer, time)
    elseif player then
        for id, actor in pairs(self.actors.visible) do
            local source = inbox and id == inbox.speaker and 0 or id
            actor.level = self.voice:level(id ~= player.id and source or nil)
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
    if not editing then self.hud:present(self.style.view(self), time) end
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
    local announced = false
    while not client.quit and not window.closing() do
        local now = clock.now()
        local dt = math.min(now - last, 0.1)
        last = now
        client:poll(dt)
        client:control(dt)
        client:render(now)
        if not announced and client.session.id and window.visible() then
            local w, h = window.size()
            print(("RoleplayCity | %s | connected | %d x %d"):format(config.name, w, h))
            io.flush()
            announced = true
        end
    end
    client:close()
end

return Client
