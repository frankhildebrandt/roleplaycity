local Bank = require("games.linden.sound.bank")
local ambience = require("games.linden.sound.ambience")
local footsteps = require("games.linden.sound.steps")
local cars = require("games.linden.sound.cars")
local combat = require("games.linden.combat.sound")
local consume = require("games.linden.consume.sound")
local Wind = require("games.linden.environment.wind")
local Sound = {}
Sound.__index = Sound
local clear = {0.17, 0, 0.035, 0, 0}
local phoneSlot = 50
local actions = {paid = "coins", bought = "coins", moved = "bag", started = "cap"}

function Sound.new(offline)
    local self = setmetatable({bank = Bank.new(offline)}, Sound)
    self:reset()
    return self
end

function Sound:reset()
    self.bank:clear()
    self.people, self.fighters, self.cars, self.doors, self.hoists = {}, {}, {}, {}, {}
    self.meals = {}
    self.listener, self.now, self.nextScene, self.suspended, self.thunder = nil, nil, nil, nil, nil
    self.inventory, self.receipt, self.credit, self.alert, self.scanner = nil, nil, nil, nil, nil
end

function Sound:close()
    self.bank.mixer:close()
end

function Sound:configure(settings)
    local master = (settings.volume - 1) / 8
    local bank = self.bank
    bank.nature = master * (settings.ambience - 1) / 8
    bank.steps = master * (settings.footsteps - 1) / 8
    bank.cars = master * (settings.traffic - 1) / 8
    bank.action = master * (settings.interaction - 1) / 8
    if master == 0 and self.enabled then self:reset() end
    self.enabled = master > 0 and bank.ready
end

-- Pan relative to camera right, attenuate from the player, never from the zoomed-out camera.
function Sound:locate(source, radius)
    if source == self.listener then return 1, 0 end
    local x, z = source.x - self.listener.x, source.z - self.listener.z
    local depth = (source.state and source.state.depth or 0) - (self.listener.state.depth or 0)
    local d = x*x + z*z + depth*depth
    if d >= radius*radius then return 0, 0 end
    d = math.sqrt(d)
    local pan = (x*self.rightX + z*self.rightZ) / math.max(1, d)
    local gain = (1 - math.max(0, d - 1) / (radius - 1))^2
    if source.state and (source.state.floor or 0) ~= (self.listener.state.floor or 0) then
        gain = gain * 0.13
    end
    return gain, pan * 0.92
end

-- The ringtone goes on until somebody answers, the caller gives up or the phone is silenced. The own phone sounds from
-- the pocket or the hand, so it has no place in the world.
local function phone(self, hud, inbox)
    local call = inbox.call
    local ringing = hud.notifications and call and call.state == "incoming"
    self.bank:loop(phoneSlot, "action", "ring" .. hud.memory:get("ring"), ringing and 0.75 or 0)
    if self.now and hud.tone ~= self.tone and hud.tone then self.bank:play("action", hud.tone.name, 0.75) end
    local alert = inbox.alert
    if self.now and hud.notifications and alert and alert ~= self.alert and (alert.alarm or alert.number and alert.app ~= "call") then
        self.bank:play("action", "ping", 0.6)
    end
    self.tone, self.alert = hud.tone, alert
end

-- A receipt or notification happens once, including while the bag covers the world.
local function notices(self, inventory, inbox)
    if not inbox then return end
    local receipt = inbox.economy
    if self.now then
        local sound
        if inventory ~= self.inventory then sound = inventory and "bag" or "zip" end
        if receipt and receipt ~= self.receipt then sound = actions[receipt.status] or sound end
        if inbox.credit and inbox.credit ~= self.credit then sound = "coins" end
        if sound then self.bank:play("action", sound, 0.69) end
    end
    self.inventory, self.receipt, self.credit = inventory, receipt, inbox.credit
end

function Sound:update(client, player, time)
    if not self.enabled then return end
    if not player then
        if self.now then self:reset() end
        return
    end
    local editor = client.editor
    local suspended = editor and editor.active or false
    if self.now and (time < self.now or time - self.now >= 0.35 or self.listener ~= player or
        (player.x-self.x)^2 + (player.z-self.z)^2 > 12^2) then self:reset() end
    if self.suspended ~= suspended then
        self.bank:clear()
        self.people, self.fighters, self.cars, self.doors, self.hoists, self.nextScene = {}, {}, {}, {}, {}, nil
        self.meals = {}
        self.suspended = suspended
    end
    notices(self, editor and editor.inventory, client.session.inbox)
    if client.hud and client.hud.memory and client.session.inbox then phone(self, client.hud, client.session.inbox) end
    self.listener, self.now, self.x, self.z = player, time, player.x, player.z
    if suspended then return end
    local world, avatars = client.world, client.scene.avatars
    local motion = avatars[player.id] and avatars[player.id].motion
    if motion and motion.flex == 0 then Wind.exposure(motion, world, player, time) end
    self.outside = motion and motion.openAir and not player.state.car and not player.state.bed or false
    self.rightX, self.rightZ = math.cos(client.camera.yaw), math.sin(client.camera.yaw)
    self.weather = world.environment and world.environment.weather or clear
    self.snow = world.environment and world.environment.snow or 0
    footsteps(self, client.actors.visible, avatars, world)
    combat(self, client.actors.visible, world)
    consume(self, client.actors.visible)
    if not self.nextScene or self.nextScene <= time then
        self.nextScene = time + 0.05
        ambience(self, world)
        if world.vehicles then cars(self, world.vehicles) end
    end
end

return Sound
