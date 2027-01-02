local Admin = require("games.linden.labor.admin")
local Lab = require("games.linden.labor")
local Commands = require("games.linden.labor.commands")
local Bridge = require("games.linden.packages.bridge")
local Simulation = require("engine.simulation")
local Actors = require("engine.client.actors")
local Camera = require("engine.client.camera")
local Figure = require("games.linden.labor.figure")
local Scene = require("engine.client.scene")
local Fonts = require("engine.client.fonts")
local Panels = require("games.linden.labor.panels")
local Panel = require("games.linden.ui.panel")
local shader = require("engine.client.shader")
local Solo = {}
Solo.__index = Solo

-- What the figure may do without an account.
local deeds = {lock = true, listen = true, talk = true, use = true, jump = true, wave = true, ride = true, ignition = true,
    latch = true, cancel = true, fall = true}

-- A map reload rebuilds the renderer, but the running binary still writes the original GPU buffers.
local function graphicsLayout()
    return shader("frame.glsl") .. shader("lamp_block.glsl")
end

-- One in-process simulation. No sockets, account, game profile, microphones or publish endpoint.
-- Only the graphics settings and the look of the figure outlive the window.
function Solo.new(id, hidden)
    assert(require("engine.packages.recipe").identifier(id), "Paketkennung prüfen")
    window.open(1280, 800, "RoleplayCity  ·  Lokales Lua-Labor", hidden or false)
    window.limit(hidden and 0 or 60)
    local fonts = Fonts.new()
    local loading = require("engine.client.loading").new(fonts, hidden)
    if loading then loading:show("Lokale Spielwelt aufbauen") end
    local Game = loading and loading:load("games.linden") or require("games.linden")
    local Style = require("games.linden.client")
    local sim, camera = Simulation.new(Game), Camera.new()
    local packs = require("engine.packages.client").new(Game.packages)
    packs.labor = Lab.new()
    local self = setmetatable({
        id=id, sim=sim, world=sim.world, me=sim:join(1, "Probe"), actors=Actors.new(Style.snap),
        scene=Scene.new(sim.world, Style, fonts, loading), packs=packs, camera=camera, fonts=fonts, time=0, lag=0,
        session={players=sim.players, id=1, inbox={}}, hidden=hidden, photos=Style.photos.new(fonts), game=Game,
    }, Solo)
    Figure.restore(self)
    Panels.attach(self)
    local layout = graphicsLayout()
    packs.reloadMap = function()
        local ok, current = pcall(graphicsLayout)
        if not ok or current ~= layout then
            return nil, "Grafikdaten geändert. Bitte das Lua-Labor mit dem passenden Client neu starten."
        end
        return require("games.linden.labor.map")(self)
    end
    self.dispatch = function(action)
        if action == "camera" then camera.first = not camera.first
        elseif action == "capture" then camera.locked = not camera.locked
        elseif action == "settings" then Panels.settings(self)
        elseif action == "map" then self:map()
        elseif deeds[action] then self.sim:action(self.me, action) end
    end
    self.pause = Style.pause.new(fonts, self.dispatch)
    if loading then loading:show("Lua-Labor einrichten") end
    self:reload(true)
    if id == "ironhook" then self.admin = Admin.new(self) end
    if not hidden and os.getenv("RPC_LAB_MCP") == "1" then Bridge.enable(packs) end
    return self
end

function Solo:reload(start)
    local lab = self.packs.labor
    local id = lab.program and not lab.program.solo and lab.program.id or self.id
    local root = "packages/" .. id
    local ok, a = pcall(Commands.anchor, lab, start and "file" or "keep", root, id, self.world, self.me, self.camera)
    if not ok then self.note = tostring(a) return end
    local result, err = lab:reload(root .. "/labor.lua", id, a, self.world, self.me, start)
    if not result then self.note = err return end
    self.id, self.note = id, nil
    if start then
        local angle = math.rad(a.yaw)
        self.me.x, self.me.z, self.me.yaw = a.x+math.sin(angle)*3.2, a.z+math.cos(angle)*3.2, angle
        self.camera.yaw, self.camera.pitch = -angle, 0.22
    end
end

-- Only the probe with the administration has a map to travel with.
function Solo:map()
    if self.admin then self.admin:map() else self.note = "Die Karte gibt es nur in der Probe ironhook" end
end

-- Whether the pause menu is the foremost one.
function Solo:resting()
    return self.pause.page and not (self.admin or self).menu
end

function Solo:control(dt)
    local focused = window.focused()
    self.pause:update(self, dt)
    if self:resting() then
        self.pause:control(self)
        self.camera:capture(false)
        return {x=0,z=0}
    end
    if not self.photos.mode and (Panels.control(self, dt) or self.admin and self.admin:control()) then
        self.camera:capture(false)
        return {x=0,z=0}
    end
    self.photos:update(self)
    if self.photos:control(self, dt) then
        self.camera:capture(false)
        return {x=0,z=0}
    end
    if focused and input.pressed(key.escape) then
        self.pause:open(self)
        return {x=0,z=0}
    end
    if focused and input.pressed(self.admin and string.byte("U") or key.f5) then self:reload(false) end
    if focused and not self.me.flight and input.pressed(string.byte("R")) then self:reload(true) end
    if focused and input.pressed(key.f2) then
        if self.packs.bridge then
            Bridge.disable(self.packs)
            self.packs.labor = Lab.new()
        else
            Bridge.enable(self.packs)
        end
    end
    self.camera:capture(focused)
    local view = self.admin and self.admin:view()
    local x, z, run, _, control = self.scene.style.controls(self.camera, dt, self.dispatch, self.me, self.session.inbox, view)
    return {x=x, z=z, run=run, control=control}, focused and not self.me.state.car and input.pressed(string.byte("Y"))
end

function Solo:update(dt, move, use)
    local still = self.scene.still
    if still then
        if not (still.ready and still.step) then return end
        dt, move = still:step(), {x = 0, z = 0}
    end
    self.time = self.time+dt
    Bridge.poll(self.packs, self.world, self.me, self.camera)
    local lab, world, player = self.packs.labor, self.world, self.me
    lab:advance(world, player, self.time, use)
    local frame = lab.frame
    world.labor = frame
    self.scene.objects:probe(frame)
    world.environment = self.sim.game.environment.preview(frame and frame.hour or 14.5, self.time, frame and frame.weather)
    local factor = frame and frame.walk or 1
    self.sim:input(player, {x=move.x*factor, z=move.z*factor, run=move.run, control=move.control})
    self.lag = self.lag+dt
    while self.lag >= self.sim.dt do
        self.sim:step()
        self.lag = self.lag-self.sim.dt
    end
    self.actors:update(self.sim.players, dt)
end

function Solo:renderWorld(capture)
    local actors, lab = self.actors.visible, self.packs.labor
    local player = actors[1]
    local warmup = self.photos:prepare(self, player)
    local after = self.scene:update(player, actors, self.time, warmup or capture, window.backend ~= nil)
    local style = self.scene.style
    local anchor = style.viewpoint(self.camera, self.me, self.scene.avatars[1])
    self.scene:fit(self.camera)
    self.camera:place(style.storey(self.world, self.me), anchor or player)
    if self.pause:films() then self.pause.film:render(self, player, self.time)
    else self.scene:render(player, actors, self.camera, self.time) end
    self.photos:expose(self)
    if self.photos.mode then
        self.photos:render(self.session)
    elseif self.settings.active then
        self.settings:render(self.scene.lens ~= nil)
    elseif not self:resting() then
        if not self.admin or not self.admin.menu then self:badge(lab) end
        if self.admin then self.admin:draw() end
        self.photos:notice()
    end
    if not (self.admin or self).menu then self.pause:render(self) end
    return after
end

function Solo:render(path)
    local after
    if self.editor.active then
        self.editor:render(self.scene.renderer, self.time)
    else
        after = self:renderWorld(path ~= nil)
    end
    self.packs:capture()
    if path then assert(window.screenshot(path)) end
    window.finish(after)
    self.photos:finish(self)
end

function Solo:badge(lab)
    require("games.linden.labor.badge")(lab, self.fonts, self.me)
    if self.admin and require("games.linden.klint.kcpd.menu").prompt(self.admin:view(),self.fonts) then return end
    if self.admin and require("games.linden.klint.rental.prompt")(self.admin:view(),self.fonts) then return end
    if self.admin and require("games.linden.klint.transit.routes").near(self.me) then
        return require("games.linden.klint.transit.menu").prompt(self, self.fonts)
    end
    if self.admin then
        require("games.linden.vehicles.prompt")(self.admin:view(), self.fonts)
        if require("games.linden.economy.prompt")(self.admin:view(), self.fonts) then return end
    end
    local w, h = window.size()
    local keys = self.admin and "M   Karte      Tab   Inventar      F5   Admin      U   Lua" or "F5   Lua laden"
    local note = self.note or (keys.."      K   Figur & Kleidung      O   Einstellungen      R   Zum Start      F2   MCP " ..
        (self.packs.bridge and "trennen" or "verbinden") .. "      F6   Foto      Esc   Pause")
    overlay.rect(w/2-math.min(512,w/2-12), h-56, math.min(1024,w-24), 34, 12, 0xdf11232a)
    Panel.label(self.fonts.body, note, w/2, h-39, 15, 0xfff9ee, math.min(992,w-48), "center")
end

function Solo.run(id)
    local self = Solo.new(id)
    local last = clock.now()
    while not window.closing() and not self.quit do
        local now = clock.now()
        local dt = math.min(now-last, 0.1)
        last = now
        self:update(dt, self:control(dt))
        self:render()
    end
    self.packs.labor:reset()
end

return Solo
