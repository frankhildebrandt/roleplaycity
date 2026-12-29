local Outfit = require("games.linden.character.outfit")
local Coat = {}
Coat.__index = Coat
local min, max = math.min, math.max

local function ease(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end

-- Observe the replicated choice. A newly equipped model and a newly visible actor
-- start in their saved pose. Reversing the same closure continues from the last frame.
function Coat.new(parts, look, previous, time)
    if not parts.coat then return end
    local pattern, slot, cut = Outfit.fastening(look)
    if not pattern then return end
    local target = look.coatClosure == 2 and 1 or 0
    local same = previous and previous.slot == slot and previous.cut == cut and previous.body == look.body
    local from = same and previous.amount or target
    local reach = same and previous.reach or 0
    local shoulder = look.body == 1 and 1.454 or 1.354
    local top, bottom = shoulder - pattern[1] / 1000, shoulder - pattern[2] / 1000
    return setmetatable({
        index = parts.coat, inner = parts.underCoat, body = look.body, slot = slot, cut = cut, pattern = pattern,
        top = (1 + top) * (pattern.diagonal and -1 or 1), bottom = pattern.zip and -bottom or bottom,
        from = from, amount = from, target = target, start = time, lift = reach, reach = reach,
        travel = math.abs(target - from) * (pattern.zip and 0.67 or 0.46),
    }, Coat)
end

-- Solve the pinch points on this rig once, in metres below the shoulder. The left
-- hand steadies the lower edge while the right hand pulls the slider or a button.
local function goals(arm, pattern, belly)
    local scale = 0.53 / (arm.upper + arm.lower)
    local shoulder = arm.shoulder
    local reach = belly / 0.177
    local function grip(x, down)
        local waist = ease((down - 0.095) / 0.175)
        local depth = 0.244 - 0.046 * waist + belly * (0.64 + 0.56 * waist)
        return arm:reach({"upperarm_r", (x - shoulder[1]) * scale, -down * scale, (depth + shoulder[3]) * scale,
            along = 0.65, fingers = {-0.86, 0.24 - 0.67 * reach, -0.21}, palm = {-0.25, -0.25, -1},
            elbow = {0.72, -1, -0.5}, forward = 0.12 + 0.24 * reach})
    end
    local top = max(0.085, pattern[1] * 0.001)
    local bottom = min(0.391 - 0.11 * reach, pattern[2] * 0.001)
    if not pattern.zip then
        local button = min(0.347, (2 * top + bottom) / 3)
        top, bottom = button - 0.021, button - 0.006
    end
    local endX = pattern.diagonal and 0.037 or 0.003
    return {
        r = {grip(pattern.zip and 0.015 or 0.056, bottom), grip(endX, top)},
        l = {grip(0.075, bottom), grip(0.037, bottom + 0.012)},
    }
end

local function free(state)
    return not (state.climb or state.bed or state.ragdoll or state.car or state.device or state.carry)
        and (state.wave or 0) <= 0 and (state.remaining or 0) <= 0
end

function Coat:drape(batch)
    local top, bottom = 0, 0
    if self.amount > 0 then top, bottom = self.top, self.bottom end
    batch:drape(self.index, self.amount, top, bottom)
    if self.inner then
        for _, index in ipairs(self.inner) do batch:drape(index, -self.amount, top, bottom) end
    end
end

function Coat:update(batch, motion, time, state)
    if self.done then return end
    local delay = self.travel > 0 and 0.28 * (1 - self.lift) or 0
    local elapsed = time - self.start
    local t = self.travel == 0 and 1 or min(1, max(0, (elapsed - delay) / self.travel))
    self.amount = self.from + (self.target - self.from) * t
    if self.amount ~= self.sent then
        self:drape(batch)
        self.sent = self.amount
    end
    local rise = delay == 0 and self.lift or self.lift + (1 - self.lift) * ease(elapsed / delay)
    self.reach = rise * (1 - ease((elapsed - delay - self.travel) / 0.33))
    self.done = t == 1 and self.reach == 0
    motion.arms.fastening = nil
    if self.reach > 0 and free(state) then
        self.goals = self.goals or goals(motion.arms.keys.arm, self.pattern, motion.belly)
        motion.arms.fastening = self
    end
end

return Coat
