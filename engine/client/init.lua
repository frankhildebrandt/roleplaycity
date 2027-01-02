local World = require("engine.world")
local Voice = require("engine.voice")
local Actors = require("engine.client.actors")
local Camera = require("engine.client.camera")
local Scene = require("engine.client.scene")
local Session = require("engine.client.session")
local Protocol = require("engine.protocol")
local Fonts = require("engine.client.fonts")
local Loading = require("engine.client.loading")
local CrashReport = require("engine.client.crash_report")
local Client = {}
Client.__index = Client

local function title(game, config)
    return "RoleplayCity  ·  " .. game.title .. "  |  " .. config.name
end

local function open(game, config)
    window.open(1280, 800, game and title(game, config) or "RoleplayCity", config.hidden or false)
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
    local fonts = Fonts.new()
    local loading = Loading.new(fonts, config.hidden)
    if loading then loading:show("Spielwelt einlesen") end
    if not game then
        local module = "games." .. config.game
        game = loading and loading:load(module) or require(module)
        window.title(title(game, config))
    end
    if window.closing() then return end
    if loading then loading:show("Gebäude und Fahrzeuge vorbereiten") end
    local world = World.new(game.layout)
    if game.prepare then game.prepare(world) end
    local style = require("games." .. game.id .. ".client")
    local self = setmetatable({
        game = game, config = config, style = style, voice = Voice.new(devices), world = world,
        actors = Actors.new(style.snap), camera = Camera.new(), scene = Scene.new(world, style, fonts, loading),
        fonts = fonts, loading = loading,
    }, Client)
    if loading then loading:pulse() end
    self.dispatch = function(action) self:action(action) end
    self.ground = style.storey and function(player, x, z) return style.storey(world, player):height(x, z) end
    self.hud = style.hud.new(fonts, self.dispatch, config)
    if style.sound and not config.hidden then self.sound = style.sound.new() end
    if style.settings then
        self.settings = style.settings.new(config, fonts)
        self.settings:apply(self)
    end
    if style.photos then self.photos = style.photos.new(fonts) end
    if style.gestures then self.gestures = style.gestures.new(fonts, self.dispatch) end
    if style.pause then self.pause = style.pause.new(fonts, self.dispatch) end
    if style.editor then self.editor = style.editor.new(config, fonts) end
    return self
end

function Client:connect()
    if self.session then
        self.loading = Loading.new(self.fonts, self.config.hidden)
        if not self.scene.tiles.x then self.scene.loading = self.loading end
    end
    if self.loading then self.loading:show("Mit dem Server verbinden") end
    if self.sound then self.sound:reset() end
    if self.hud and self.hud.reset then self.hud:reset() end
    self.voice:close()
    if self.gestures then self.gestures:close() end
    self.session = Session.new(self.game, self.config)
    self.session.world = self.world
    if self.loading then self.loading.host = self.session.host end
    if self.session.inbox and self.session.inbox.enter then self.session.inbox:enter(self.world) end
    if self.game.replication then self.session.replication = self.game.replication.receiver(self.world) end
    self.actors = Actors.new(self.style.snap)
end

function Client:action(action)
    local me, subject = self.session.players[self.session.id], nil
    if self.pause then self.pause:heed(action) end
    if action == "use" and me and self.style.service then
        local service, key = self.style.service(self.world, me, self.session)
        action, subject = service or action, key
    end
    if action == "editor" and me and self.style.locker and self.style.locker(me) then
        self.session:action("duty")
    elseif action == "editor" and me and me.state and me.state.duty then
        if self.session.inbox then self.session.inbox:notify("Im Dienst", "E in deiner Umkleide für Zivilkleidung") end
    elseif action == "gestures" and self.gestures and me then
        self.gestures:open(me, self.session.players, self.world)
    elseif action == "settings" and self.settings then
        if self.hud and self.hud.dismiss then self.hud:dismiss() end
        self.settings:open()
    elseif action == "capture" then
        self.camera.locked = not self.camera.locked
    elseif action == "photo" and self.photos then
        self.photos:act(self, "finder")
    elseif action == "microphone" then
        self.silenced = not self.silenced
    elseif action == "mute" then
        self.voice.muted = not self.voice.muted
    elseif action == "camera" then
        self.camera.first = not self.camera.first
    elseif self.hud and self.hud.screens and self.hud.screens[action] then
        if self.session.players[self.session.id] then self.hud:launch(action, self.style.view(self)) end
    elseif (action == "editor" or action == "sheet" or action == "pockets") and self.editor then
        if me and (action ~= "pockets" or self.editor.economy) then
            if self.hud and self.hud.dismiss then self.hud:dismiss() end
            local ink = self.session.inbox and self.session.inbox.ink
            self.editor:open(me, action ~= "editor", ink and ink[me.id], action == "pockets", subject)
        end
    else
        self.session:action(action)
    end
end

-- Another phone means another figure. Whatever is open belongs to the one before.
function Client:follow(inbox)
    if self.inbox == inbox then return end
    self.inbox = inbox
    if self.hud and self.hud.reset then self.hud:reset() end
    if self.gestures then self.gestures:close() end
end

function Client:poll(dt)
    local session, still = self.session, self.scene and self.scene.still
    session:poll(function(id, gain, packet, line, sequence)
        local speaker, listener = session.players[id], session.players[session.id]
        if line == Protocol.radio then
            if not self:tuned() then return end
            return self.voice:direct(line, packet, sequence, self.game.radio.place(listener), id)
        elseif line == Protocol.phone then
            if speaker and listener then self:overhear(speaker, listener, gain, packet, sequence) end
            return
        elseif line then
            local receiver = self.game.voice.receiver
            return self.voice:direct(line, packet, sequence, receiver and receiver(session.inbox.call))
        end
        -- Voice and door snapshots travel on independent channels.
        if not still then self.world.open = session.open end
        if not self.game.voice or not listener or not speaker then return end
        local audible, rise, muffle, source = self.game.voice.gain(self.world, speaker, listener, self.actors.visible)
        if audible > 0 then
            self.voice:receive(speaker, listener, self.camera, math.min(gain, audible), packet, sequence, rise, muffle, source)
        end
    end)
    -- Keep receiving snapshots and sound. While a photograph accumulates, presentation rests or follows its exposure.
    local view, now = session, clock.now()
    if still and not session.closed and session.players[session.id] and not session.inbox.paused then
        if not (still.ready and still.step) then return self.actors.visible[session.id] end
        dt = still:step()
        view, now = still.tape or session, still.time
    end
    self.world.open = view.open
    self.world.belongings = session.inbox and session.inbox.ground
    self.world.environment = session.environment and session.environment:at(now, view.players[session.id])
    if session.replication then session.replication:update(dt, view.players) end
    self.actors:update(view.players, dt, view.tick, self.ground)
    if self.style.avatar and self.style.avatar.prepare then
        local visible = self.actors.visible
        if visible[session.id] then self.style.avatar.prepare(visible[session.id], true) end
        for id, actor in pairs(visible) do
            if id ~= session.id then self.style.avatar.prepare(actor, false) end
        end
    end
    if session.inbox and session.inbox.ink then
        for id, actor in pairs(self.actors.visible) do actor.ink = session.inbox.ink[id] end
    end
    self:follow(session.inbox)
    if self.editor then self.editor:sync(session) end
    if self.editor and self.editor.active and self.editor.form then
        if self.settings and self.settings.active then self.settings:cancel() self.settings:apply(self) end
        if self.hud.device then self.hud:dismiss() end
        if self.gestures then self.gestures:close() end
    end
    if session.closed then self.voice:close() end
    return self.actors.visible[session.id]
end

-- The far end of somebody else's call sounds from the phone in their hand.
function Client:overhear(carrier, listener, gain, packet, sequence)
    if not (self.scene and self.scene.still) then self.world.open = self.session.open end
    local audible, rise, muffle = self.game.voice.aloud(self.world, carrier, listener, self.actors.visible)
    if audible <= 0 then return end
    self.voice:receive({id = Voice.phones + carrier.id}, listener, self.camera, math.min(gain, audible), packet, sequence,
        rise, muffle, {x = carrier.x, z = carrier.z, tone = "phone"})
end

function Client:tuned()
    local me = self.session.players[self.session.id]
    return self.game.radio and me and self.game.radio.channel(me, self.session.inbox)
end

-- A press belongs to the channel it began on. After losing focus or changing departments the key must be released.
function Client:radioing(permitted)
    if not (self.style.pushToRadio and self.style.pushToRadio()) then
        self.pressed = nil
    else
        local channel = permitted and self:tuned() or false
        if self.pressed == nil then self.pressed = channel end
        if self.pressed ~= channel then self.pressed = false end
    end
    return self.pressed
end

-- Require a fresh press after typing, losing focus or changing the destination of speech. The radio key names its
-- own destination, so it may interrupt the room or a call. Letting go of it never reopens the previous one.
function Client:transmit(talk, permitted)
    local session = self.session
    local line = session.inbox and session.inbox.line
    local held = self.style.pushToTalk and self.style.pushToTalk()
    local radio = self:radioing(permitted)
    if radio then line, held, talk = Protocol.radio, Protocol.radio, true end
    if not held or radio and self.held ~= Protocol.radio then
        self.blocked = false
    elseif not talk or (self.held and self.line ~= line) then
        self.blocked = true
    end
    -- Someone still holding a cut radio key expects the channel, so an open microphone must not fill the room.
    if self.pressed == false and self:tuned() then self.blocked = true end
    if self.line and self.line ~= line then self.resumeAt = clock.now() + 0.6 end
    self.held, self.line = held, line
    local active = self.game.voice and session.id and talk and not self.blocked
    local microphone = self.game.voice and session.id and not self.silenced and not self.microphoneOff
    local auto = microphone and permitted and not self.blocked and clock.now() >= (self.resumeAt or 0)
    self.voice:capture(microphone and active, function(frame, sequence) session:voice(frame, sequence, line) end, auto, line)
end

-- Nobody leaves by accident, so the game asks first.
function Client:leave()
    if self.pause then self.pause:ask() else self.quit = true end
end

function Client:control(dt)
    local editing = self.editor and self.editor.active
    local settings = self.settings
    if self.style.handheld then self.style.handheld(self, dt) end
    if self.photos then self.photos:update(self) end
    if self.pause then self.pause:update(self, dt) end
    if self.session.closed then
        if settings and settings.active then settings:cancel() settings:apply(self) end
        if self.camera then self.camera:capture(false) end
        if input.pressed(key.escape) then self.quit = true
        elseif input.pressed(key.enter) then self:connect() end
        return
    end
    local x, z, run, talk, control = 0, 0, false, false, false
    local automatic = false
    local paused = self.session.inbox and self.session.inbox.paused
    if self.pause and self.pause.asked then
        self.pause:control(self)
    elseif paused then
        if self.hud and self.hud.device then self.hud:dismiss(true) end
        if self.gestures and self.gestures.active then self.gestures:close() end
        local asked = self.hud and self.hud.revive and window.focused() and self.hud:revive(self.session.inbox)
        if input.pressed(key.escape) and window.focused() and not asked then self:leave() end
    elseif settings and settings.active then
        settings:control()
        settings:apply(self)
    elseif self.gestures and self.gestures.active then
        self.gestures:input()
    elseif editing then
        self.editor:control(dt)
        if self.editor.leave then
            self.editor.leave = nil
            self:leave()
        end
        self.editor:sync(self.session)
    elseif self.photos and self.photos:control(self, dt) then
        automatic = false
    else
        local consumed
        local resting = self.pause and self.pause.page and not (self.hud and self.hud.device)
        if resting then
            self.pause:control(self)
            consumed = true
        elseif self.hud and self.hud.control then
            consumed, talk = self.hud:control(self.style.view(self), dt)
        end
        if not consumed then
            local me = self.session.players[self.session.id]
            if input.pressed(key.escape) and window.focused() then
                if self.pause and me and me.state then self.pause:open(self) else self.quit = true end
            else
                local inbox = self.session.profile and self.session.profile.created and self.session.inbox
                x, z, run, talk, control = self.style.controls(self.camera, dt, self.dispatch, me, inbox, self.hud and self.style.view(self))
                automatic = true
            end
        elseif self.hud and self.hud.app == "call" and self.session.inbox.line then
            automatic = true
        end
    end
    local replication, stamp = self.session.replication, nil
    if replication and replication.steer and not (self.scene and self.scene.still) then
        local id = self.session.id
        stamp = replication:steer(self.session.players[id], self.actors.visible[id], dt, x, z, run, control)
    end
    self.session:move(x, z, run, control, stamp)
    local modal = (settings and settings.active) or (self.editor and self.editor.active)
    modal = modal or (self.gestures and self.gestures.active) or (self.photos and self.photos.mode)
    modal = modal or (self.pause and self.pause.page)
    local ready = self.session.players[self.session.id] and window.focused() and not modal and not self.quit
    local device = self.hud and self.hud.device
    if self.camera then self.camera:capture(ready and not device and not paused) end
    self:transmit(ready and talk or false, ready and automatic and (not device or self.hud.app == "call"))
    self.session.host:flush()
end

local function finish(capture, afterSubmit)
    if capture then assert(window.screenshot(capture), "Could not write " .. capture) end
    window.finish(afterSubmit)
end

function Client:render(time, capture)
    local inbox = self.session.inbox
    self.voice:update(self.session.players, inbox and inbox.line, self:tuned())
    local player = self.actors.visible[self.session.id]
    if self.loading and not player then
        local status = self.session.closed and self.session.status
            or self.session.id and "Spielfigur und Startposition abrufen" or "Mit dem Server verbinden"
        window.begin()
        self.loading:draw(status, clock.now() - self.loading.start, self.session.closed)
        return finish(capture)
    end
    local paused = player and inbox and inbox.paused
    local editing = not paused and self.editor and self.editor.active and player
    local afterSubmit
    if editing then
        if self.loading then self.loading:show("Charaktererstellung vorbereiten") end
        self.editor:render(self.scene.renderer, time)
    elseif player and not paused and self.hud and self.hud.preview then
        self.hud.preview:render(self.scene.renderer, time)
    elseif player then
        for id, actor in pairs(self.actors.visible) do
            local source = inbox and id == inbox.speaker and 0 or id
            actor.level = self.voice:level(id ~= player.id and source or nil)
            if id ~= player.id then actor.level = math.max(actor.level, self.voice:level(-id)) end
        end
        if self.style.packages and not self.scene.still then self.style.packages(self, self.session.players[player.id]) end
        local defer = window.backend ~= nil
        local warmup = self.photos and self.photos:prepare(self, player)
        afterSubmit = self.scene:update(player, self.actors.visible, time, warmup or capture ~= nil, defer)
        local anchor
        if self.style.viewpoint then
            anchor = self.style.viewpoint(self.camera, self.session.players[player.id], self.scene.avatars[player.id])
        end
        local storey = self.style.storey
        self.scene:fit(self.camera)
        self.camera:place(storey and storey(self.world, player) or self.world, anchor or player)
        if self.pause and self.pause:films() then
            self.pause.film:render(self, player, time)
        else
            self.scene:render(player, self.actors.visible, self.camera, time)
        end
        if self.photos then self.photos:expose(self) end
        local packs = self.session.packages
        if packs and packs.preview and not (self.photos and self.photos.mode) and not self.hud.device and not paused and not self.session.closed then
            local a = (packs.preview.target or packs.preview.removed).anchor
            if (player.x-a.x)^2 + (player.z-a.z)^2 < 32^2 then packs.preview.displayed = true end
        end
    else
        window.begin()
    end
    self.loading = nil
    if self.sound then
        local listening = player and not paused and not self.session.closed and window.focused()
        self.sound:update(self, listening and player or nil, time)
    end
    local photo = self.photos and self.photos.mode
    if photo and player and not paused then
        self.photos:render(self.session)
    elseif not paused and self.settings and self.settings.active and player then
        self.settings:render(self.scene.lens ~= nil)
    elseif not paused and self.gestures and self.gestures.active and player then
        self.gestures:render()
    elseif not paused and not editing and not (self.pause and self.pause:covers(self.hud)) then
        self.hud:present(self.style.view(self), time)
    end
    if self.pause and (player or self.pause.asked) then self.pause:render(self) end
    if player and not photo and self.hud and self.hud.notice and not (self.pause and self.pause.asked) then
        self.hud:notice(inbox, editing and self.editor, player)
        if self.photos and not self.hud.device and not editing and not paused then self.photos:notice() end
    end
    if self.session.packages then self.session.packages:capture() end
    finish(capture, afterSubmit)
    if self.photos then self.photos:finish(self) end
end

function Client:close()
    if self.sound then self.sound:close() end
    self.camera:capture(false)
    self.voice:close()
    self.session:close("Beendet")
end

-- Loading can take minutes on a cold shader cache. Reserve the way to the server before it starts.
local function play(run)
    local config = run.config
    config.link = net.reserve(config.host, config.port)
    local client = Client.new(nil, config)
    if not client or window.closing() then return end
    run.client = client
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

function Client.run(config)
    math.randomseed(os.time() + math.floor(clock.now() * 1e6))
    CrashReport.watch({config = config}, play)
end

return Client
