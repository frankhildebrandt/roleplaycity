local Gear = require("games.linden.gear")
local Hold = require("games.linden.props.hold")
local Solver = require("games.linden.props.solver")
local Acts = require("games.linden.activities")
local Litters = require("games.linden.aid.litter")
local Levels = require("games.linden.levels")
local Props = {}
Props.__index = Props

function Props.new(world, players)
    return setmetatable({world = world, players = players, holds = {}, solver = Solver.new(world), time = 0}, Props)
end

local function occupied(self, body)
    for _, player in pairs(self.players) do
        if player.seatObject == body.item then return true end
    end
    return false
end

-- A player can back away if a tipping object lands against their shoes.
function Props:contact(player, box, x, z)
    if box.litter then return Litters.passes(player, box.litter, x, z) end
    local d = self.world.dynamic
    local body = d.list[d.ids[box.object]]
    if not body then return false end
    if body.held == player.id then return true end
    local dx, dz = x - player.x, z - player.z
    if (box.x-player.x)*dx + (box.z-player.z)*dz <= 0 then return true end
    if player.state.carry or body.held or not player.pushSpeed or self.time < (body.nextPush or 0)
        or occupied(self, body) then return false end
    local length = math.sqrt(dx*dx + dz*dz)
    body.nextPush = self.time + 0.31
    self.solver:push(body, player, dx/length, dz/length)
    return false
end

local function pickup(self, player)
    local closest, best = nil, 1.65^2
    local world = self.world
    local layer = Levels.view(world, player.state.floor)
    local from = {x = player.x, y = layer:height(player.x,player.z) + 1.20, z = player.z}
    for _, body in ipairs(world.dynamic.list) do
        local dx, dz = body.x - player.x, body.z - player.z
        local distance = dx*dx + dz*dz
        if distance < best and body.floor == player.state.floor and not body.held and not occupied(self, body)
            and -dx*math.sin(player.yaw) - dz*math.cos(player.yaw) > 0.4*math.sqrt(distance) then
            local hold = Hold.new(body, player, world)
            if layer:trace(from, body, 0.015, hold.ignore) == 1
                and hold:clear(player.x, player.z, player.yaw, 0) then
                closest, best = hold, distance
            end
        end
    end
    return closest
end

function Props:use(player)
    local state = player.state
    if state.sitting or state.bed or state.device or state.ragdoll or state.activity or state.lift
        or state.floor > 2 then return false end
    local hold = self.holds[player]
    if hold and hold.litter then
        if hold.litter.stage ~= "push" then return false end
        hold:release()
        return true
    end
    if hold then
        if not hold:clear(player.x, player.z, player.yaw, hold.turn) then return false end
        Acts.begin(player, 4)
        state.carry = nil
        hold.lowering = true
    else
        hold = pickup(self, player)
        if not hold or Gear.hinders(self.world, player) then return false end
        self.holds[player] = hold
        local body = hold.body
        self.solver:detach(body.id)
        body.held, body.asleep, state.carry = player.id, false, body.id
        Acts.begin(player, 3)
    end
    player.speed = 0
    return true
end

function Props:canMove(player, x, z)
    local hold = self.holds[player]
    return hold and hold:clear(x, z, player.yaw, hold.turn)
end

function Props:canTurn(player, yaw)
    local hold = self.holds[player]
    return hold and hold:arc(yaw, hold.turn)
end

function Props:rotate(player)
    local hold = self.holds[player]
    if not hold or hold.litter or player.state.activity then return false end
    local angle = hold.turn + math.pi/4
    if not hold:arc(player.yaw, angle) then return false end
    hold.turn = angle % (math.pi*2)
    hold:place(1.05)
    return true
end

-- Even a dropped connection must release the same body, with no deferred ownership in the new session.
function Props:leave(player)
    local hold = self.holds[player]
    if not hold then return end
    if hold.litter then return hold:release() end
    player.state.carry, self.holds[player] = nil, nil
    hold.body.held = nil
    self.solver:wake(hold.body)
end

local function smooth(t)
    t = math.max(0, math.min(1, t))
    return t*t*(3-2*t)
end

-- Match the animation's contact window before the rigid solver takes over.
function Props:step(dt)
    self.time = self.time + dt
    for player, hold in pairs(self.holds) do
        local state, body = player.state, hold.body
        local elapsed = 1.5 - (state.remaining or 0)
        if hold.litter then -- The crew moves it, see aid/litter/crew.lua.
        elseif hold.lowering then
            hold:place(1.05 + (body.h/2 + 0.07 - 1.05) * smooth(elapsed/0.75))
            if elapsed >= 0.83 then self:leave(player) end
        elseif elapsed >= 0.64 then
            local lift = smooth((elapsed-0.81)/0.60)
            hold:place(body.h/2 + (1.05 - body.h/2) * lift)
        end
    end
    self.solver:step(dt)
end

return Props
