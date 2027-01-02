local curve = require("games.linden.vehicles.coachwork.curve")
local gloss, dark = 0x3d14191c, 0x0c1013
-- Shares of the half width and of the height, from the foot over the shoulder to the middle.
local section = {{1,0}, {0.97,0.45}, {0.86,0.8}, {0.62,0.96}, {0,1}}
local coarse = {{1,0}, {0.86,0.85}, {0,1}}

-- An intake on the roof whose back runs down over the rear window to the engine as a spine. "line" lists its
-- stations from front to rear: Z, half width, and the heights of its foot and its crest. The foot lies just below
-- the roof. The dark mouth opens at the first station.
return function(body)
    local s, rows = body.shape.airbox, {}
    local knots, line = {{}, {}, {}}, {}
    for _, p in ipairs(s.line) do
        for i = 1, 3 do table.insert(knots[i], {p[1], p[i+1]}) end
    end
    for i, list in ipairs(knots) do line[i] = curve(list) end
    local first, last, count = s.line[1][1], s.line[#s.line][1], body:steps(12, 2)
    local function loop(z, margin)
        local half, low, high = line[1](z) - margin, line[2](z), line[3](z) - margin
        local places = {}
        for k, p in ipairs(body.near and section or coarse) do places[k] = {half*p[1], low + (high-low)*p[2], z} end
        return places
    end
    for k, p in ipairs(loop(first, 0)) do rows[k] = {p} end
    for i = 1, count do
        for k, p in ipairs(loop(first + (last-first)*(i/count)^1.3, 0)) do rows[k][i+1] = p end
    end
    body:grid(rows, s.color or gloss, true)
    local rim, throat, lip, floor, back = loop(first, 0), loop(first, 0.01), {}, {}, first + body:steps(0.12, 0.007)
    for k, p in ipairs(throat) do
        p[3] = first + 0.006
        lip[k] = {rim[k], p, {p[1], p[2], back}}
        floor[k] = {p[1], p[2], back}
    end
    body:grid(lip, function(_, k) return k == 1 and (s.color or gloss) or dark end)
    for k = 1, #floor-1 do body:quad(floor[k], {0, floor[k][2], back}, {0, floor[k+1][2], back}, floor[k+1], dark) end
end
