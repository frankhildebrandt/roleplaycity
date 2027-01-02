local Emotes = require("games.linden.character.animation.emotes")
local Forms = require("games.linden.dancing.forms")

-- The timeline of one dancer. Everything counts in beats, and every beat lies on the clock of the world: at a tempo of
-- 120 somebody steps at every half second since the server began. So two people who never agreed on anything are on the
-- same beat as long as they share a tempo.
--   id            the move that is running              from     the moment of its first beat on that clock
--   base          the dance to return to after a link   tempo    beats per minute
--   due           the beat at which the next one begins, nothing while the dance just goes on
--   plan          what follows then, {id, beats}        choreo   the choreography behind it: steps and the current one
local Score = {}
local floor, ceil, max = math.floor, math.ceil, math.max

-- A change needs this much of a beat to reach everybody before it happens.
local notice = 0.4

-- Keep the beat of the floor as long as the dance fits it.
local function fitting(id, tempo)
    local range = Emotes[id].range
    return tempo and tempo >= range[1] and tempo <= range[2] and tempo or Emotes[id].tempo
end

-- Move a moment to the nearest beat of the world.
local function snap(time, tempo)
    return floor(time * tempo / 60 + 0.5) * 60 / tempo
end

-- A dance that somebody begins alone joins the loop where everybody else is. With "first" it starts at its first step.
function Score.new(id, clock, tempo, first)
    tempo = fitting(id, tempo)
    return {id = id, base = id, tempo = tempo, clock = clock, from = first and snap(clock, tempo) or 0, plan = {}}
end

function Score.beat(score)
    return (score.clock - score.from) * score.tempo / 60
end

-- The next moment at which the running move may end. A link always plays to its end.
local function cue(score)
    local move = Emotes[score.id]
    if move.once then return move.beats end
    return max(1, ceil((Score.beat(score) + notice) / move.cue)) * move.cue
end

local function queue(plan, from, id, beats, index)
    for _, link in ipairs(Forms.route(from, Emotes[id].form)) do plan[#plan + 1] = {id = link} end
    plan[#plan + 1] = {id = id, beats = beats, index = index}
end

-- Plan the next step of the choreography. It starts over after the last one.
local function continue(score)
    local choreo = score.choreo
    local index = choreo.index % #choreo.steps + 1
    local step = choreo.steps[index]
    queue(score.plan, Forms.after(score.id, score.base), step.id, step.loops * Emotes[step.id].beats, index)
end

-- Begin a move at a moment of the world clock. A new tempo starts with the closest beat of its own.
local function enter(score, move, at)
    local tempo = fitting(move.id, score.tempo)
    score.from = tempo == score.tempo and at or snap(at, tempo)
    score.id, score.tempo = move.id, tempo
    if Emotes[move.id].once then
        score.due = Emotes[move.id].beats
        return
    end
    score.base, score.due = move.id, move.beats
    if move.index then
        score.choreo.index = move.index
        continue(score)
    end
end

-- Follow the clock and carry out everything that has become due.
function Score.advance(score, clock)
    score.clock = clock
    while score.due and Score.beat(score) >= score.due - 1e-6 do
        local at = score.from + score.due * 60 / score.tempo
        enter(score, table.remove(score.plan, 1) or {id = score.base}, at)
    end
    return score.id
end

-- Change to another dance at the next cue, over the links it takes. Returns false if nothing would change.
function Score.choose(score, id)
    local last = score.plan[#score.plan]
    if not score.choreo and (last and last.id or score.id) == id then return false end
    score.choreo, score.plan = nil, {}
    if score.id == id then
        score.due = nil
        return true
    end
    score.due = cue(score)
    queue(score.plan, Forms.after(score.id, score.base), id)
    return true
end

-- Put one short move in between and go on with whatever was planned. A step of a choreography keeps its length apart
-- from that. Only one accent waits at a time.
function Score.accent(score, id)
    local following = score.plan[1]
    if Emotes[score.id].once or following and Emotes[following.id].from == "any" then return false end
    local due = cue(score)
    if not following then
        table.insert(score.plan, 1, {id = score.base})
    elseif score.due > due then
        table.insert(score.plan, 1, {id = score.base, beats = score.due - due})
    end
    score.due = math.min(score.due or due, due)
    table.insert(score.plan, 1, {id = id})
    return true
end

-- Dance a list of {id, loops} over and over. It takes over at the next cue.
function Score.perform(score, steps)
    score.choreo, score.plan = {steps = steps, index = 0}, {}
    continue(score)
    score.due = cue(score)
end

-- Begin with the first step of a choreography instead of a single dance.
function Score.open(steps, clock, tempo)
    local first = steps[1]
    local score = Score.new(first.id, clock, tempo, true)
    score.choreo, score.due = {steps = steps, index = 1}, first.loops * Emotes[first.id].beats
    continue(score)
    return score
end

-- Take over the moment of somebody else, so both show the same step.
function Score.copy(score, other)
    score.id, score.base, score.from, score.tempo, score.clock = other.id, other.base, other.from, other.tempo, other.clock
    score.plan, score.choreo, score.due = {}, nil, nil
end

-- The next move somebody asked for, if anything is planned. The links on the way there do not count.
function Score.upcoming(score)
    for _, move in ipairs(score.plan) do
        local from = Emotes[move.id].from
        if not from or from == "any" then return move.id end
    end
end

return Score
