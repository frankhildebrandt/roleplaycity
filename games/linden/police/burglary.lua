-- Breaking a door open, closing it again behind the burglar, and the hands of the locksmith in the backyard. Every function
-- gets the service and the player, and returns the reason if it is refused.
local Breach = require("games.linden.doors.breach")
local Combat = require("games.linden.combat")
local Doors = require("games.linden.doors")
local Economy = require("games.linden.economy.service")
local Flows = require("games.linden.treasury.flows")
local Levels = require("games.linden.levels")
local Locksmith = require("games.linden.police.locksmith")
local Record = require("games.linden.economy.record")
local Shift = require("games.linden.jobs.shift")
local Weapons = require("games.linden.combat.weapons")
local Burglary = {mend = 8, blow = 1.6}

-- Every blow with the crowbar is an ordinary one, so everybody around sees and hears it.
local function swing(player, door)
    local state = player.state
    if state.activity then return end
    player.yaw = math.atan2(player.x - door.x, player.z - door.z)
    state.activity, state.remaining = Combat.strike, Weapons.crowbar.strike[1]
    state.wave, state.emote = 0, nil
end

-- The whole department hears of a break-in: as a message of the hotline, and without it as a line on the screen.
local function alarm(self, player)
    local place = self.sim.game.location(self.sim.world, player)
    self.records.journal:add(1, "Alarmanlage", "Einbruch", place)
    self.hotline:report(1, "Alarmanlage", "Tür aufgebrochen: " .. place, player)
    for _, other in pairs(self.sim.players) do
        if Shift.may(other, "arrest") and other.hotline ~= 1 then self.send(other.id, "police alarm " .. place) end
    end
end

function Burglary.pry(self, player)
    local world = self.sim.world
    local door = Breach.at(world, player)
    if not door then return "gone" end
    if self.tasks[player] then return end
    return self:begin(player, "pry", Breach.seconds, function()
        return Breach.at(world, player) ~= door and "gone" or nil
    end, function()
        world.open[door.lockId], world.open[door.brokenId] = nil, true
        world.locks:keepState(door)
        alarm(self, player)
    end, {every = Burglary.blow, act = function() swing(player, door) end})
end

-- Close a broken door and lock it. Whoever may lock it anyway repairs it at once, the police leaves a seal.
function Burglary.mendDoor(self, player)
    local world = self.sim.world
    local door = Breach.near(world, player)
    local own = door and world.locks:may(player, door)
    if not door or Breach.sealed(world, door) then return "gone" end
    if not own and not Shift.may(player, "arrest") then return "rights" end
    if self.tasks[player] then return end
    local radius = self.sim.game.radius
    return self:begin(player, "mend", Burglary.mend, function()
        if Breach.near(world, player) ~= door or Breach.sealed(world, door) then return "gone" end
        if not Doors.clear(door, Levels.peers(player, self.sim.players), radius) then return "doorway" end
    end, function()
        if not Doors.close(world, player, Levels.peers(player, self.sim.players), door, radius) then return "doorway" end
        world.open[door.lockId], world.open[door.brokenId] = true, not own or nil
        world.locks:keepState(door)
        if not own then self:note(player, "Tür versiegelt", self.sim.game.location(world, player)) end
    end)
end

-- Take the seal off again. The door stays broken until somebody repairs it.
function Burglary.unseal(self, player)
    local world = self.sim.world
    local door = Breach.near(world, player)
    if not door or not Breach.sealed(world, door) then return "gone" end
    if not Shift.may(player, "arrest") then return "rights" end
    world.open[door.lockId] = nil
    world.locks:keepState(door)
    self:note(player, "Siegel entfernt", self.sim.game.location(world, player))
end

-- The locksmith only works while no officer can see it and the database can remember it. The cuffs come off right after
-- the payment, before anything else can fail.
function Burglary.pick(self, player)
    local function possible()
        if not player.state.cuffs or player.state.tie then return "free" end
        if not Locksmith.near(player) then return "left" end
        if self.bonds:guarded(player) then return "watched" end
        if self.exhibits:offline() then return "error" end
    end
    if self.tasks[player] then return end
    return self:begin(player, "pick", Locksmith.seconds, possible, function()
        local draft = Record.copy(player.economy)
        Flows.change(draft, "cash", -math.min(draft.cash, Locksmith.price), "locksmith")
        if draft.cash ~= player.economy.cash and not Economy.commit(self.sim, player, draft) then return "error" end
        self.bonds:cuff(player)
        Economy.show(self.exchange, player)
        self:tell(player, "picked")
    end)
end

return Burglary
