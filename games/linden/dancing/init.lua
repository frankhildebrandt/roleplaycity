local Choreo = require("games.linden.dancing.choreo")
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Forms = require("games.linden.dancing.forms")
local Nearby = require("games.linden.dancing.nearby")
local Poles = require("games.linden.poles")
local Score = require("games.linden.dancing.score")
local Travel = require("games.linden.dancing.travel")

-- The dance mode of a player on the server. Whoever dances has a table "player.dance": its timeline, see score.lua,
-- plus the place, the partner and the person whose moves it follows. Everything else of the game only needs this:
--   start(player, id, clock, players)    begin to dance, or change to another dance on the beat
--   accent(player, id)                   one short move in between
--   perform(player, steps, clock)        dance a choreography, a list of {id, loops}
--   approach(player, other)              face somebody and dance there, without anybody to let go again
--   join(player, other, clock)           take over every move of somebody, leave(player) to end that
--   stop(player)
-- New dances only need their own file, see character/animation/dances/routine.lua.
local Dancing = {}

local function show(player)
    local dance = player.dance
    local move, state = Emotes[dance.id], player.state
    local left = 2 - 2 * (Score.beat(dance) / move.beats % 1)
    -- A remainder below half a 5 ms network tick would read as a stop on the upper floors.
    state.wave, state.emote = left < 0.0025 and (move.once and 0.0025 or 2) or left, dance.id
    state.tempo = dance.tempo ~= move.tempo and dance.tempo or nil
end

-- Remember the place, as the way there was part of the dance.
function Dancing.arrive(player)
    local dance = player.dance
    if dance then dance.x, dance.z, dance.floor = player.x, player.z, player.state.floor end
end

local function begin(player, score)
    player.dance, score.trade = score, player.tradeTick
    Dancing.arrive(player)
    show(player)
    return true
end

-- Another gesture has to end first, and a dance at the pole needs a free one within reach.
local function ready(player, move, players)
    local busy = (player.state.wave or 0) > 0 and not Dance.current(player.state)
    return not busy and move.available(player) and not (move.pole and Poles.taken(player, players))
end

-- Something else may already have taken over the hands, and that gesture goes on.
function Dancing.stop(player)
    local state = player.state
    if Dance.is(state.emote) then state.wave, state.emote = 0, nil end
    player.dance, state.tempo = nil, nil
end

-- Nobody can join a climb halfway up, so the pole always begins with its first beat and never waits for a cue.
function Dancing.start(player, id, clock, players)
    local move, dance = Emotes[id], player.dance
    clock = clock or dance and dance.clock or 0
    if not move or move.once then return false end
    if not dance or move.pole or Emotes[dance.id].pole then
        if dance and dance.id == id or not ready(player, move, players) then return false end
        return begin(player, Score.new(id, clock, dance and dance.tempo, move.pole))
    end
    dance.leader = nil
    return Score.choose(dance, id)
end

-- Without an ID the style of the dance brings its own accent.
function Dancing.accent(player, id)
    local dance = player.dance
    if not dance or dance.leader or Emotes[dance.id].pole then return false end
    id = id or Emotes[dance.base].style.accents[1]
    return Emotes[id].from == "any" and Score.accent(dance, id)
end

function Dancing.perform(player, steps, clock, players)
    local dance = player.dance
    clock = clock or dance and dance.clock or 0
    if dance and not Emotes[dance.id].pole then
        dance.leader = nil
        Score.perform(dance, steps)
        return true
    end
    return ready(player, Emotes[steps[1].id], players) and begin(player, Score.open(steps, clock))
end

function Dancing.approach(player, other)
    local dance = player.dance
    if not dance or Emotes[dance.id].pole or other == player then return false end
    dance.partner, dance.approach = other, other ~= nil or nil
    return true
end

-- Whoever sets the moves for somebody, over any number of people in between.
local function head(player)
    local seen = {}
    while player.dance and player.dance.leader and not seen[player] do
        seen[player], player = true, player.dance.leader
    end
    return player
end

function Dancing.join(player, other, clock)
    local first = head(other)
    if first == player or not first.dance or Emotes[first.dance.id].pole then return false end
    local dance = player.dance
    if not dance then
        if not ready(player, Emotes[first.dance.base]) then return false end
        begin(player, Score.new(first.dance.base, clock or first.dance.clock))
        dance = player.dance
    elseif Emotes[dance.id].pole or dance.leader == first then
        return false
    end
    dance.leader = first
    Score.copy(dance, first.dance)
    show(player)
    return true
end

-- Go on with the own moves, from the one that is running.
function Dancing.leave(player)
    local dance = player.dance
    if not dance or not dance.leader then return false end
    dance.leader, dance.due = nil, Emotes[dance.id].once and Emotes[dance.id].beats or nil
    return true
end

-- Being pushed aside on a full floor does not matter, unless it is away from a pole. A journey to another place ends the
-- dance, and so does booking a purchase.
local function lasts(player, move)
    local dance, state = player.dance, player.state
    local slack = Emotes[dance.id].pole and 0.01 or 0.5
    return state.wave > 0 and state.emote == dance.id and Emotes[dance.id].lasts(player, move)
        and dance.trade == player.tradeTick and dance.floor == state.floor and Travel.distance(dance, player) < slack
end

-- Once per tick, before the player moves. Returns whether the dance goes on.
function Dancing.tick(player, dt, move, clock, players)
    local dance = player.dance
    if not dance then return false end
    if not lasts(player, move) then
        Dancing.stop(player)
        return false
    end
    Dancing.arrive(player)
    clock = clock or dance.clock + dt
    if dance.partner and not Travel.present(player, dance.partner, players) then dance.partner, dance.approach = nil, nil end
    local leader = dance.leader
    if leader and not (leader.dance and not Emotes[leader.dance.id].pole and Travel.present(player, leader, players)) then
        Dancing.leave(player)
    end
    if dance.leader then
        Score.copy(dance, leader.dance)
        dance.clock = clock
    else
        Score.advance(dance, clock)
    end
    show(player)
    return true
end

-- The way for this tick and its speed, or nothing if the player does not travel in a dance.
function Dancing.steer(player, move, dt)
    local dance = player.dance
    if not dance or Emotes[dance.id].pole then return move end
    return Travel.steer(player, move, dt), Travel.pace(dance.tempo)
end

-- What the dancer sees on the screen, see stage.lua: the next move, partner and leader, 0 for none, and in a
-- choreography the number of the step and its text.
function Dancing.summary(player)
    local dance = player.dance
    if not dance then return "off" end
    local choreo = dance.choreo
    return ("%d %d %d%s"):format(Score.upcoming(dance) or 0, dance.partner and dance.partner.id or 0,
        dance.leader and dance.leader.id or 0, choreo and (" %d %s"):format(math.max(1, choreo.index), Choreo.write(choreo.steps)) or "")
end

-- Report changes only to the dancer.
function Dancing.report(player, send)
    local text = Dancing.summary(player)
    if (player.danceNote or "off") == text then return end
    player.danceNote = text
    send(player.id, "dance " .. text)
end

local function choose(player, players, id, accept)
    if id then
        local other = players and players[tonumber(id)]
        return other and Nearby.find(player, {other}, nil, accept)
    end
    return Nearby.find(player, players or {}, nil, accept)
end

-- Requests from the client. "emote:20" begins or changes a dance. The others read
--   dance:stop     dance:accent     dance:accent:41     dance:perform:20x2.22x1
--   dance:with     dance:with:7     dance:apart         dance:join     dance:join:7     dance:own
-- Without a number the closest person is meant.
function Dancing.request(player, action, clock, players)
    local verb, detail = action:match("^dance:(%a+):?(.*)$")
    detail = detail ~= "" and detail or nil
    if verb == "stop" then
        if not Dance.is(player.state.emote) then return false end
        Dancing.stop(player)
        return true
    elseif verb == "accent" then
        local id = tonumber(detail)
        if detail and not (Dance.is(id) and Emotes[id]) then return false end
        return Dancing.accent(player, id)
    elseif verb == "perform" then
        local steps = detail and Choreo.read(detail)
        return steps ~= nil and Dancing.perform(player, steps, clock, players)
    elseif verb == "apart" then
        return player.dance ~= nil and player.dance.partner ~= nil and Dancing.approach(player)
    elseif verb == "own" then
        return Dancing.leave(player)
    elseif verb == "with" then
        local other = choose(player, players, detail)
        return other ~= nil and Dancing.approach(player, other)
    elseif verb == "join" then
        local other = choose(player, players, detail, Nearby.dancing)
        return other ~= nil and Dancing.join(player, other, clock)
    end
    return false
end

Dancing.accents = Forms.accents

return Dancing
