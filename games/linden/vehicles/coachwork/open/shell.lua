local Frame = require("games.linden.vehicles.coachwork.open.frame")
local Glass = require("games.linden.vehicles.glass")
local House = require("games.linden.vehicles.coachwork.house")
-- The closed soft top on the hull of Soft.spec: fabric over the edge of the roof, its level part with the seams of the
-- bows, and the rear pillars around a window of glass.
local Shell = {}
local raised = 0.004

-- Places along the roof as shares of its length, and how far a seam or a sag lifts the fabric there. The fabric sags a
-- little between its bows, and a seam marks each of them.
local function bows(body, last)
    local list, count = {{last-2, 0}}, body:steps(body.shape.soft.bows, 2)
    for i = 0, count do
        if body.near and i > 0 and i < count then
            for _, step in ipairs({{-0.018,0}, {-0.012,0.0045}, {0.012,0.0045}, {0.018,0}}) do list[#list+1] = {i/count + step[1], step[2]} end
        else list[#list+1] = {i/count, 0} end
        if body.near and i < count then list[#list+1] = {(i+0.5)/count, -0.004} end
    end
    table.sort(list, function(a, b) return a[1] < b[1] end)
    return list
end

-- Places around the roof edge with the share of the edge at which the fabric begins. It lies on the rail of the
-- windscreen and hangs a little over the cabin behind it, so the place at the end of the rail comes twice.
local function places(body, last)
    local list = {}
    local function add(from, pieces, start)
        for i = 0, pieces-1 do list[#list+1] = {from + i/pieces, start} end
    end
    add(0, body:steps(6, 2), 0.42)
    add(1, body:steps(4, 1), 0.42)
    for _, bow in ipairs(bows(body, last)) do
        local v = 2 + bow[1]
        if v <= last then list[#list+1] = {v, 0.42} end
        if v >= last then list[#list+1] = {v, 0} end
    end
    add(3, body:steps(4, 1), 0)
    add(4, body:steps(6, 2), 0)
    list[#list+1] = {5, 0}
    return list
end

local function edge(body, last)
    local rows, inner, pieces, hull = {}, {}, body:steps(3, 1), body.hull
    for i, p in ipairs(places(body, last)) do
        local v, start, rim = p[1], p[2], hull:lid(p[1])
        rows[i] = {start > 0 and hull:at("brow", v, start) or hull:at("house", v, 0.96)}
        for k = 0, pieces-1 do rows[i][k+2] = hull:at("brow", v, start + (1-start)*k/pieces, -raised) end
        rows[i][pieces+2] = {rim[1], rim[2]+raised, rim[3]}
        inner[i] = {start > 0 and hull:at("brow", v, start, 0.03) or hull:at("house", v, 0.92, 0.032), {rim[1], rim[2]-0.03, rim[3]}}
    end
    body:grid(rows, body.paint)
    body:grid(inner, House.lining, true)
end

local function level(body, last)
    local hull, across, rows, inner = body.hull, body:steps(6, 2), {}, {}
    for i = 0, across do
        rows[i+1], inner[i+1] = {}, {}
        for k, bow in ipairs(bows(body, last)) do
            local rim = hull:lid(2 + bow[1])
            local p = hull:roof(rim[1]*i/across, rim[3])
            rows[i+1][k] = {p[1], p[2] + raised + bow[2]*math.min(1, 2*(1-i/across)), p[3]}
            inner[i+1][k] = {p[1], p[2]-0.03, p[3]}
        end
    end
    body:grid(rows, body.paint)
    body:grid(inner, House.lining, true)
end

-- A dark shelf under the rear window hides the painted lid of the top.
local function shelf(body)
    local s, rows, count = body.shape, {}, body:steps(6, 2)
    local front, rear = s.shelf, s.boot.window
    for i = 0, count do
        local share = 1 - i/count
        rows[i+1] = {{rear[1]*share, rear[2]-0.02, sink = -0.006}, {rear[1]*share, front[2], sink = -0.006}}
    end
    body:skin("deck", rows, House.lining)
end

function Shell.fabric(body)
    local last = Frame.reach(body.hull)
    edge(body, last)
    level(body, last)
    House.cantrail(body)
    House.tail(body)
    shelf(body)
end

-- The side windows with the black posts between them.
function Shell.panes(body)
    local hull, s, count, rise = body.hull, body.shape, body:steps(8, 3), body:steps(4, 1)
    local p = s.soft.pane
    local function at(share, t, depth)
        local z = p[1] + (p[3]-p[1])*share + ((p[2]-p[1]) + (p[4]-p[2] - p[3]+p[1])*share)*t
        local v, h = hull:locate(z, s.belt + (s.lintel-s.belt)*t)
        return hull:at("house", v, h, depth)
    end
    local function field(from, to, pieces, depth, color, back)
        local rows = {}
        for i = 0, pieces do
            rows[i+1] = {}
            for k = 0, rise do rows[i+1][k+1] = at(from + (to-from)*i/pieces, k/rise, depth) end
        end
        body:grid(rows, color, back)
    end
    field(0, 1, count, 0.008, Glass.clear)
    for _, post in ipairs(s.soft.posts or {}) do
        for _, back in ipairs({false, true}) do field(post - 0.011, post + 0.011, 1, 0.006, House.rubber, back) end
    end
end

-- Few faces for the far distance.
function Shell.distant(body)
    local hull, rows = body.hull, {}
    for i, v in ipairs({1, 2, 3, 4, 5}) do rows[i] = {hull:foot(v), (hull:head(v)), hull:lid(v)} end
    rows[1][1] = rows[1][2]
    body:grid(rows, function(i, k) return k == 1 and i ~= 3 and 0x1550707c or body.paint end)
    local first, last = hull:lid(0), hull:lid(5)
    body:quad(hull:lid(1), {0, first[2], first[3]}, {0, last[2], last[3]}, hull:lid(4), body.paint)
    body:quad(hull:head(1), {0, hull:head(0)[2], hull:head(0)[3]}, {0, first[2], first[3]}, hull:lid(1), body.paint)
end

return Shell
