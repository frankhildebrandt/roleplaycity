local Ends = require("games.linden.vehicles.coachwork.ends")
local dark, bar, chrome = 0x0e1214, 0x2a3236, 0x3dd9dedd

-- A strip across the opening that follows the bow of the nose: its height, its thickness and its depth.
local function slat(body, half, y, thick, front, back, color)
    local rows, count = {}, body:steps(2, 1)
    for i = 0, count do
        local u = body.hull:across(-1, half*i/count)
        local function at(h, depth) return body.hull:at("wall", u, y+h, depth) end
        rows[i+1] = {at(-thick,back), at(-thick,front), at(thick,front), at(thick,back)}
    end
    body:grid(rows, color)
end

-- An upright bar with a rounded front.
local function post(body, x, low, high, color)
    local rows = {}
    for i, p in ipairs({{0.0045,0.03}, {0.004,0.012}, {0,0.007}, {-0.004,0.012}, {-0.0045,0.03}}) do
        local u = body.hull:across(-1, x + p[1])
        rows[i] = {body.hull:at("wall", u, low, p[2]), body.hull:at("wall", u, high, p[2])}
    end
    body:grid(rows, color, true)
end

-- The opening lies in a chrome frame. Level slats or upright posts stand in front of its dark ground.
return function(body, at)
    local s = body.shape.nosepiece.grille
    local low, high = s.low + 0.011, s.high - 0.011
    local function width(y) return s.foot + (s.half-s.foot)*(y-s.low)/(s.high-s.low) - 0.0105 end
    Ends.ring(body, -1, {at(0,0), at(0.002,-0.005), at(0.008,-0.005), at(0.01,0.002)}, chrome)
    Ends.ring(body, -1, {at(0.01,0.002), at(0.011,0.045)}, dark)
    Ends.patch(body, -1, {{0,low}, {width(low),low}, {width(high),high}, {0,high}}, 0.045, dark)
    if s.line then slat(body, width(s.line), s.line, 0.005, 0.002, 0.03, chrome) end
    if not body.near then return end
    for i = 1, s.slats or 0 do
        local y = low + (high-low)*i/(s.slats+1)
        slat(body, width(y), y, 0.0035, 0.008, 0.03, bar)
    end
    for i = 1, s.posts or 0 do
        local x = s.half * (i-0.5)/s.posts
        local foot = x > width(low) and low + (high-low)*(x-width(low))/(width(high)-width(low)) or low
        post(body, x, foot, high, s.tone or bar)
    end
end
