local Arch = require("games.linden.vehicles.transit.bus.arch")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Livery = require("games.linden.vehicles.transit.bus.livery")
local Window = require("games.linden.vehicles.transit.bus.window")
local dark, slat, amber, lining = 0x0d1215, 0x3d2c373d, 0x3df09a2c, 0xa9b1ae
-- Both sides of the bus between the corners: panels with flaps in the skirt, wheel arches, windows and the louvres at
-- the tail.
local Flank = {}

-- The heights of a panel from its folded lower edge to the windows.
local function heights(body)
    local s = body.shape
    local rows = {{s.low + 0.012, sink = 0.035}, {s.low, sink = 0.004}, {s.low + 0.05, sink = 0}}
    Joint.insert(rows, s.hem, body.near, function(y, sink) return {y, sink = sink} end)
    for _, y in ipairs(body.near and {0.7, s.line[1], s.line[2], s.band[1]} or {s.line[1], s.line[2], s.band[1]}) do
        rows[#rows+1] = {y, sink = 0}
    end
    return rows
end

-- A panel between two places, with upright joints at the edges of its flaps.
function Flank.panel(body, from, to, joints)
    local s, rows, columns = body.shape, heights(body), {{from, sink = 0}}
    for _, z in ipairs(body.near and joints or {}) do
        Joint.insert(columns, z, true, function(u, sink) return {u, sink = sink} end)
    end
    columns[#columns+1] = {to, sink = 0}
    local skin = {}
    for i, column in ipairs(columns) do
        skin[i] = {}
        for k, row in ipairs(rows) do skin[i][k] = {column[1], row[1], sink = math.max(column.sink, row.sink)} end
    end
    body:skin("wall", skin, function(_, k)
        local y = rows[k+1][1]
        if k == 1 then return dark end
        return y < s.hem + 0.008 and body.plastic or y > s.line[1] + 0.001 and y < s.line[2] + 0.001 and body.accent or body.paint
    end)
    Window.grid(body, {from, 0.38, to, s.band[1]}, 1, 1, 0.05, lining, true)
end

-- Latches and the amber marker lamps in the skirt.
local function marks(body, from, to, joints)
    local function raised(u, y, w, h, color)
        Window.grid(body, {u-w/2, y-h/2, u+w/2, y+h/2}, 1, 1, -0.004, color)
    end
    raised(from + 0.13, 0.378, 0.115, 0.052, 0x14191c)
    raised(from + 0.13, 0.378, 0.096, 0.034, amber)
    for _, z in ipairs(joints) do raised(z - 0.07, 0.41, 0.032, 0.02, 0x3d8b9698) end
    if to - from > 2 then raised(to - 0.3, 0.35, 0.16, 0.06, 0x14191c) end
end

-- Black metal with slats lets the air to the engine.
local function louvres(body)
    local s = body.shape
    local from, to = s.left[#s.left][2], body.hull.aft
    Window.grid(body, {from, s.band[1], to, s.band[2]}, 1, body:steps(4, 1), 0, Window.gloss)
    Window.grid(body, {from, s.band[1], to, s.band[2]}, 1, 1, 0.05, lining, true)
    if not body.near then return end
    Window.grid(body, {from + 0.05, 1.24, to - 0.05, 2.24}, 1, 2, -0.001, dark)
    for i = 0, 10 do
        local y, rows = 1.27 + i*0.09, {}
        for k, u in ipairs({from + 0.05, to - 0.05}) do
            rows[k] = {{u, y, sink = 0}, {u, y + 0.012, sink = -0.011}, {u, y + 0.062, sink = 0}}
        end
        body:skin("wall", rows, slat)
    end
end

local function windows(body, list)
    local s = body.shape
    for i, w in ipairs(list) do
        Window.build(body, {w[1], s.band[1], w[2], s.band[2]}, {w[1] + 0.04, s.band[1] + 0.045, w[2] - 0.04, s.band[2] - 0.06}, {round = 0.055})
        if body.near and i % 2 == 0 then
            Window.grid(body, {w[1] + 0.04, 2.085, w[2] - 0.04, 2.112}, 1, 1, 0.001, Window.gloss)
            Window.grid(body, {w[1] + 0.04, 2.085, w[2] - 0.04, 2.112}, 1, 1, 0.02, Window.gloss, true)
        end
        if body.near and i > 1 then Window.grid(body, {w[1] - 0.004, s.band[1], w[1] + 0.004, s.band[2]}, 1, 4, -0.0015, Window.rubber) end
    end
end

-- "panels" lists the closed parts below the windows with the joints of their flaps.
function Flank.build(body, axle, panels, glass)
    for sign = -1, 1, 2 do Arch.build(body, sign*axle) end
    for _, p in ipairs(panels) do
        Flank.panel(body, p[1], p[2], p.joints)
        if body.near and p.joints then marks(body, p[1], p[2], p.joints) end
    end
    windows(body, glass)
    louvres(body)
    Livery.build(body, panels)
end

return Flank
