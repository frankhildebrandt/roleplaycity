local Dance = require("games.linden.gestures.dance")
local Carry = require("games.linden.character.animation.dances.carry")
local Poses = require("games.linden.character.animation.emote_poses")
local Track = require("games.linden.character.animation.dances.track")
local Routine = {}
local max, min = math.max, math.min

-- A step reads {beat, out, ahead}: the place of the sole in metres from the middle of the body for a leg of 0.88 m.
--   turn   toes outwards in radians    heel   angle of the raised heel, negative for raised toes
--   up     height of a foot that stays in the air    lift   arc on the way, none for a turn on the ball
--   span   beats on the way            axis   1 puts the ball right below the body, for a full turn on it
-- A step without lift or a new place keeps the sole on the ground.
local function feet(steps, shift, beats)
    local keys = {}
    for i, step in ipairs(steps) do
        local last = steps[(i - 2) % #steps + 1]
        local up = step.up or 0
        local moved = step[2] ~= last[2] or step[3] ~= last[3] or up ~= (last.up or 0) or step.axis ~= last.axis
        keys[i] = {
            at = step[1] + shift, span = step.span or 0.5, out = step[2], ahead = step[3],
            turn = step.turn or 0.12, heel = step.heel or 0, up = up, axis = step.axis or 0, lift = step.lift or moved and 0.04 or 0,
        }
        assert(keys[i].lift + up + (last.up or 0) > 0 or not moved, "A planted sole would slide")
    end
    return Track.new(keys, beats)
end

-- The ground both soles can reach, to look for edges before the first step.
local function reach(tracks)
    local out, ahead, behind = 0, 0, 0
    for _, track in ipairs(tracks) do
        for _, key in ipairs(track) do
            if key.up == 0 then
                out, ahead, behind = max(out, key.out), max(ahead, key.ahead), min(behind, key.ahead)
            end
        end
    end
    return {out = out, ahead = ahead, behind = -behind}
end

-- A hand reads {beat, goal, span}. Without a span it stays on the move for the whole time in between.
local function hand(keys, shift, beats, flow)
    local track = {}
    for i, key in ipairs(keys) do
        local last = keys[i - 1] and keys[i - 1][1] or keys[#keys][1] - beats
        track[i] = {at = key[1] + shift, goal = key[2], span = key.span or key[1] - last}
    end
    return {up = Poses.dance.up, down = Poses.dance.down, flow = flow or 0, track = Track.new(track, beats)}
end

-- Another move can take over after this many beats, where a bar or at least half a phrase ends.
local function cue(beats)
    return beats % 4 == 0 and 4 or beats % 3 == 0 and 3 or 2
end

-- Turn the description of a dance into a gesture that loops. The left side repeats the right one "shift" beats later
-- unless it has steps or keys of its own. "steps" and "arms" can name another "shift". Without keys the arms hang as
-- they do in a standing figure. "move" sets the body at a beat within the loop. Lifting the arms takes "span" seconds and lowering them "release" seconds.
-- "form" names the posture of the dance, see dancing/forms.lua. A link between two dances has "from" and "to" instead
-- and plays its beats a single time. "carry" replaces the steps of a dance on the spot, see carry.lua.
function Routine.new(data)
    local beats, shift, arms = data.beats, data.shift or data.beats / 2, data.arms
    local routine = {
        id = data.id, label = data.label, note = data.note, beats = beats,
        side = "both", loop = true, sustain = true, available = Dance.available, lasts = Dance.lasts,
        form = data.form or data.to or "open", from = data.from, to = data.to, once = data.from ~= nil, cue = data.cue or cue(beats),
        span = data.span or 0.46, release = data.release or 0.44, shape = data.shape or "soft", trail = data.trail,
        arm = data.arm or arms and hand(arms, 0, beats, data.flow), beat = data.beat,
    }
    if arms then routine.left = hand(arms.left or arms, arms.left and 0 or arms.shift or shift, beats, data.flow) end
    local steps, move = data.steps, data.move
    if data.carry then
        local scale
        steps, scale = Carry.steps(move, beats, data.carry)
        move = Carry.move(move, scale)
    end
    if steps then
        routine.feet = {feet(steps.left or steps, steps.left and 0 or steps.shift or shift, beats), feet(steps, 0, beats)}
        routine.reach = reach(routine.feet)
        for _, step in ipairs(steps) do routine.pivot = routine.pivot or step.axis ~= nil end
    end
    function routine.move(p, time)
        return move(p, time * routine.rate % beats, routine)
    end
    return routine
end

-- The tempo of a style sets the length of the loop for all its dances. They also fit music between the two tempos of
-- the range.
function Routine.pace(routine, tempo, range)
    routine.tempo, routine.range = tempo, range or {tempo, tempo}
    routine.rate, routine.period = tempo / 60, routine.beats * 60 / tempo
    return routine
end

return Routine
