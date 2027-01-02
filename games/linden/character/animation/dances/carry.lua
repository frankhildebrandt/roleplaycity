local Carry = {}
local abs, max, min = math.abs, math.max, math.min
local samples = 96
local trunk, head = {"bow", "chest", "arch", "lean"}, {"pitch", "yaw", "roll"}

-- Sideways swing of the hips over one loop, from -1 on the left leg to 1 on the right one, and its largest value.
local function swing(move, beats)
    local list, peak = {}, 0
    for i = 0, samples - 1 do
        local p = {}
        move(p, i * beats / samples)
        list[i], peak = p.transfer, max(peak, abs(p.transfer))
    end
    for i, side in pairs(list) do list[i] = side / peak end
    return list, peak
end

-- Beats during which the leg on this side carries next to nothing.
local function rests(list, beats, sign)
    local found, start = {}, nil
    local function free(i) return sign * list[i % samples] < -0.5 end
    for i = 0, 2 * samples - 1 do
        if free(i) and not free(i - 1) then start = i end
        if start and start < samples and not free(i + 1) then
            found[#found + 1], start = {from = start * beats / samples, to = (i + 1) * beats / samples}, nil
        end
    end
    return found
end

-- The free foot draws in on its ball and lies flat again just before the weight comes back.
local function keys(list, beats, sign, stance)
    local out, turn = stance.out, stance.turn
    local steps = {}
    for _, rest in ipairs(rests(list, beats, sign)) do
        local span = min(0.7, (rest.to - rest.from) / 2)
        steps[#steps + 1] = {rest.from + span, out - 0.035, 0.04, turn = turn + 0.10, heel = 0.42, lift = 0.025, span = span}
        steps[#steps + 1] = {rest.to, out, 0, turn = turn, lift = 0.020, span = span}
    end
    return steps[1] and steps or {{0, out, 0, turn = turn}}
end

-- Derive the steps of a dance that stays on its spot from the swing of its hips, so feet and weight always agree.
-- "stance" sets "out" and "turn" of a flat foot. Also returns the scale that brings the hips all the way over each foot.
function Carry.steps(move, beats, stance)
    local list, peak = swing(move, beats)
    local steps = keys(list, beats, 1, stance)
    steps.left = keys(list, beats, -1, stance)
    return steps, 1 / peak
end

-- Stretch the standing leg and let the movement travel upwards: the hips lead, the trunk answers, the head comes last.
function Carry.move(move, scale)
    local later, last = {}, {}
    local function follow(p, from, names)
        for _, name in ipairs(names) do p[name] = from[name] or 0 end
    end
    return function(p, beat)
        move(p, beat)
        p.transfer = p.transfer * scale
        p.dip = p.dip * (1 - 0.65 * p.transfer * p.transfer)
        move(later, beat - 0.18)
        move(last, beat - 0.34)
        follow(p, later, trunk)
        follow(p, last, head)
    end
end

return Carry
