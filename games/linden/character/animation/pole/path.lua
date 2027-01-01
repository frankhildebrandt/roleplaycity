local Track = require("games.linden.character.animation.dances.track")
local Path = {size = 24}
local sin, cos, pi = math.sin, math.cos, math.pi

-- The way of a dancer around a pole, in metres for a leg of 0.88 m. The pole stands in the middle, "turn" counts whole
-- rounds from the place where the dancer started and "face" turns the body away from the pole, to the right below zero.
--   body(p, beat)   sets turn, radius, face and the height "rise" above standing
--   hands.l, .r     keys {beat, height, grip, span}: the height above the shoulder of a standing figure. Zero grip
--                   frees the hand for the arms of the routine, and a hand on the way up lets go of the pole
--   feet.l, .r      keys {beat, span=, lift=} with one of three places
--                     turn, radius, heel     a footprint on the ground
--                     out, up, ahead, knee   in the air, beside the standing body, and "hem" instead of "up" in a skirt
--                     clamp, up, knee        on the pole, {to its right, in front of it} as the dancer sees it, above the ground
-- "turns" gives the rounds of one loop.
function Path.new(data, beats)
    local path = {body = data.body, turns = data.turns, hands = {}, feet = {}}
    for i, side in ipairs({"l", "r"}) do
        local hands, feet = {}, {}
        for k, key in ipairs(data.hands[side]) do
            hands[k] = {at = key[1], height = key[2], grip = key[3] or 1, span = key[4] or 0.6}
        end
        for k, key in ipairs(data.feet[side]) do
            key.at, key.span = key[1], key.span or 0.8
            feet[k] = key
        end
        path.hands[i], path.feet[i] = Track.new(hands, beats), Track.new(feet, beats)
    end
    return path
end

local p = {}

-- Place a footprint, or a foot that moves along with the body: x, z, height, heading, heel, share in the air, knee.
local function place(to, key, sign, round, hem)
    if key.radius then
        local angle = 2 * pi * (key.turn - round)
        to[1], to[2], to[3] = key.radius * sin(angle), key.radius * cos(angle), 0
        to[4], to[5], to[6], to[7] = angle - pi / 2 - sign * 0.12 + (key.yaw or 0), key.heel or 0, 0, 0
        return to
    end
    local angle, yaw = 2 * pi * p.turn, 2 * pi * p.turn + p.face
    local radius, out, ahead, up = p.radius, key.out, key.ahead, (hem and key.hem or key.up) + p.rise
    if key.clamp then
        local aside, near = key.clamp[1], key.clamp[2]
        to[1], to[2], up = aside * cos(angle) + near * sin(angle), near * cos(angle) - aside * sin(angle), key.up
    else
        to[1] = radius * sin(angle) + out * cos(yaw) - ahead * sin(yaw)
        to[2] = radius * cos(angle) - out * sin(yaw) - ahead * cos(yaw)
    end
    to[3], to[4], to[5], to[6], to[7] = up, yaw, 0, 1, key.knee or 0
    return to
end

local first, second = {}, {}

-- Write the whole figure into one list, so that a change between two dances can blend every part alike: angle, radius,
-- heading, rise, then height and grip of both hands, then seven values for each foot and last how far each hand is off
-- the pole. A skirt keeps the knees lower.
function Path.sample(path, beat, to, hem)
    path.body(p, beat)
    to[1], to[2], to[3], to[4] = 2 * pi * p.turn, p.radius, 2 * pi * p.turn + p.face, p.rise
    for i, track in ipairs(path.hands) do
        local key, share, way = Track.find(track, beat)
        local last = key.previous
        to[3 + 2 * i] = last.height + (key.height - last.height) * share
        to[4 + 2 * i] = last.grip + (key.grip - last.grip) * share
        to[22 + i] = key.height > last.height and last.grip * key.grip * sin(pi * way) or 0
    end
    for i, track in ipairs(path.feet) do
        local key, share, way = Track.find(track, beat)
        -- A key from the round before counts its turns from there.
        local round = key.at > beat + key.span and path.turns or 0
        local last = key.previous
        place(first, last, 2 * i - 3, last.at > key.at and path.turns or round, hem)
        place(second, key, 2 * i - 3, round, hem)
        local base = 1 + 7 * i
        for k = 1, 7 do to[base + k] = first[k] + (second[k] - first[k]) * share end
        if share < 1 then to[base + 3] = to[base + 3] + (key.lift or 0.05) * sin(pi * way) end
    end
    return to
end

return Path
