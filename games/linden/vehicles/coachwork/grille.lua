local Ends = require("games.linden.vehicles.coachwork.ends")
local dark, bar, chrome = 0x0e1214, 0x2a3236, 0x3dd9dedd

-- A strip across the opening that follows the bow of the nose: its height, its thickness and its depth.
local function strip(body, from, to, y, half, front, back, color)
    local rows, count = {}, body:steps(2, 1)
    for i = 0, count do
        local u = body.hull:across(-1, from + (to-from)*i/count)
        local function at(h, depth) return body.hull:at("wall", u, y+h, depth) end
        rows[i+1] = {at(-half,back), at(-half,front), at(half,front), at(half,back)}
    end
    body:grid(rows, color)
end

-- The opening lies in a chrome frame, slats stand in front of its dark ground. A bar in body colour with a leaning
-- mark in the middle is the sign of the island maker.
return function(body, at)
    local s = body.shape.nosepiece
    local low, high, half = unpack(s.grille)
    Ends.ring(body, -1, {at(0,0), at(0.002,-0.005), at(0.008,-0.005), at(0.01,0.002)}, chrome)
    Ends.ring(body, -1, {at(0.01,0.002), at(0.011,0.045)}, dark)
    strip(body, 0, half-0.011, (low+high)/2, (high-low)/2-0.011, 0.045, 0.045, dark)
    if not body.near then return end
    for i = 1, 7 do strip(body, 0, half-0.012, low + 0.011 + (high-low-0.022)*i/8, 0.0035, 0.008, 0.03, bar) end
    strip(body, 0, 0.034, (low+high)/2, (high-low)/2-0.01, 0.002, 0.03, body.paint)
    for side = -1, 1, 2 do body.g:box(side*0.0345, (low+high)/2, body.shape.front+0.017, 0.003, high-low-0.02, 0.03, body.paint) end
    body.g:box(0, (low+high)/2, body.shape.front+0.001, 0.03, 0.082, 0.014, body.top, 0, 0, 0.4)
end
