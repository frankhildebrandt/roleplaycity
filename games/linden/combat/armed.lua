local Arm = require("games.linden.character.animation.arm")
local Combat = require("games.linden.combat")
local Grasp = require("games.linden.combat.grasp")
local Models = require("games.linden.combat.models")
local Rotation = require("games.linden.character.animation.rotation")
local Sights = require("games.linden.combat.sights")
local Stances = require("games.linden.combat.stances")
local Swing = require("games.linden.combat.swing")
local Weapons = require("games.linden.combat.weapons")
local Armed = {}
Armed.__index = Armed
local exp, max, min = math.exp, math.max, math.min
local fist = {1.12, 1.18, 1.22, 1.26, -0.03, 0.10, 0.12, 0.36, 0.95}
local trigger = {0.62, 1.18, 1.22, 1.26, -0.03, 0.06, 0.02, 0.02, 0.35}
local recoil, spark = 0.13, 0.055
local cache = {}

local function ease(t)
    t = max(0, min(1, t))
    return t * t * (3 - 2 * t)
end

local function towards(value, target, step)
    return value < target and min(target, value + step) or max(target, value - step)
end

-- Solve every weapon once per rig.
local function solve(pose, body)
    if cache[body] then return cache[body] end
    local arm = Arm.new(pose)
    local set = {hand = Grasp.measure(pose, arm)}
    for id, stance in pairs(Stances) do set[id] = (stance.keys and Swing or Sights).new(arm, stance) end
    cache[body] = set
    return set
end

function Armed.new(pose, body)
    return setmetatable({pose = pose, set = solve(pose, body), raised = 0, amount = 0, slope = 0, tilt = 0, sink = 0,
                         chest = {0, 0}, goal = {Rotation.new(), Rotation.new(), Rotation.new()}}, Armed)
end

-- Snapshots round the remaining time up. Run on between them and start over with the next attack.
local function clock(self, state, dt)
    local left = state.activity == Combat.strike and state.remaining
    if not left then self.left, self.elapsed = nil, nil return end
    local t = max(0, self.weapon.strike[1] - left)
    if self.left and left <= self.left then t = max(t, self.elapsed + dt) end
    self.left, self.elapsed = left, t
end

-- Reach the weapon's first pose, strike through it and settle again. The pistol only follows its sight and kicks.
local function blend(self, stance, dt)
    local t, raised = self.elapsed, ease(self.raised)
    if stance.keys then
        local swing = self.set[self.weapon.id]
        local length = self.weapon.strike[1]
        local weight = t and ease(t / swing.first) * ease((length - t) / (length - swing.last)) or 0
        self.a, self.b, self.share = swing:at(t or 0)
        self.back = t and t > swing.last and ease((t - swing.last) / (length - swing.last)) or 0
        self.amount = max(raised, weight)
        return
    end
    local kick = t and recoil * exp(-11 * t) * min(1, 60 * t) or 0
    self.a, self.b, self.share = self.set[self.weapon.id]:at(self.slope + kick)
    self.back, self.amount = 0, raised
end

function Armed:update(state, dt)
    local weapon = Weapons[state.weapon]
    if weapon ~= self.weapon then
        self.weapon, self.raised, self.left = weapon, dt >= 0.25 and state.aim and 1 or 0, nil
        self.slope = state.aim or 0
    end
    if not weapon then self.amount = 0 return end
    clock(self, state, dt)
    self.raised = towards(self.raised, state.aim and 1 or 0, dt / 0.28)
    if state.aim then self.slope = self.slope + (state.aim - self.slope) * (1 - exp(-18 * dt)) end
    local stance = Stances[weapon.id]
    blend(self, stance, dt)
    local a, b, first = self.a, self.b, self.set[weapon.id][1]
    local function between(read)
        local value = read(a) + (read(b) - read(a)) * self.share
        return value + (read(first) - value) * self.back
    end
    self.tilt = stance.hang + (between(function(key) return key.tilt end) - stance.hang) * self.amount
    self.sink = between(function(key) return key.sink end) * self.amount
    for i = 1, 2 do self.chest[i] = between(function(key) return key.chest[i] end) * self.amount end
end

-- Find the pose of one arm at this moment. After the follow-through it returns to the first key.
local function goal(self, side)
    local a, b, first, now = self.a[side], self.b[side], self.set[self.weapon.id][1][side], self.goal
    for i = 1, 3 do
        local q, from = now[i], a[i]
        q[1], q[2], q[3], q[4] = from[1], from[2], from[3], from[4]
        Rotation.mix(Rotation.mix(q, b[i], self.share), first[i], self.back)
    end
    for _, key in ipairs({"forward", "raise"}) do
        local value = a[key] + (b[key] - a[key]) * self.share
        now[key] = value + (first[key] - value) * self.back
    end
    return now
end

-- Close the right hand around a lowered weapon and let the arm swing on. "free" fades out below a load or a device.
function Armed:reach(arm, mix, free)
    if not self.weapon then return end
    local hand = self.weapon.range and trigger or fist
    if arm.sign == 1 then mix(arm.shown, arm.shown, hand, free) end
    local amount = self.amount * free
    if amount > 0 then mix(arm.shown, goal(self, arm.name), arm.sign == 1 and hand or fist, amount) end
end

-- Put the shoulders and knees into the attack while the eyes stay on the target.
function Armed:bend(motion)
    if not self.weapon or self.amount == 0 then return end
    local pose, lean, turn = self.pose, self.chest[1], self.chest[2]
    if self.sink > 0 then motion:crouch(self.sink, 0.35 * self.sink) end
    pose:turn("spine_01", -0.45 * lean, 0.30 * turn, 0)
    pose:turn("spine_02", -0.25 * lean, 0.30 * turn, 0)
    pose:turn("spine_03", -0.30 * lean, 0.40 * turn, 0)
    pose:turn("neck_01", 0.40 * lean, -0.45 * turn, 0)
    pose:turn("head", 0.45 * lean, -0.50 * turn, 0)
end

function Armed:draw(renderer)
    local weapon = self.weapon
    if not weapon then return end
    renderer:attach(Models.mesh(weapon.id), self.pose, "hand_r", Grasp.mount(self.set.hand, self.tilt))
    if weapon.range and self.elapsed and self.elapsed < spark then
        renderer:attach(Models.mesh("flash"), self.pose, "hand_r", Grasp.mount(self.set.hand, self.tilt))
    end
end

return Armed
