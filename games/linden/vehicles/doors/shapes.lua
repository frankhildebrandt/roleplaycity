local models = require("games.linden.vehicles.catalog")
local Body = require("games.linden.vehicles.coachwork.body")
local rad = math.rad

-- A door follows the joints that are drawn on the body. Its panel reaches from the sill to the belt, its pane from
-- there to the roof. Both end at an inner plane just outside the lining and the seats. Z runs from front to rear.
local function panel(front, rear, bottom, belt, inner)
    return {low = inner, high = inner, {front[1], bottom, 1}, {front[2], belt[1], 0}, {rear[2], belt[2], 1}, {rear[1], bottom, 1}}
end

-- "rim" closes the edge of a painted frame around the glass. A curved upper edge lists its places from front to rear.
local function pane(front, rear, belt, top, low, high, rim)
    rim = rim and 1 or 0
    local cut = {low = low, high = high, {front[1], belt[1], rim}}
    for i, p in ipairs(type(top) == "table" and top or {{front[2], top}, {rear[2], top}}) do cut[i+1] = {p[1], p[2], rim} end
    cut[#cut+1] = {rear[1], belt[2], 0}
    return cut
end

-- The way a door opens: "hinge" around its front edge, "slide" along the side, "wing" upwards, "leaf" into the bus.
local function door(way, turn, front, rear, x, cuts)
    return {way = way, turn = turn, front = front, rear = rear, x = x, cuts = cuts}
end

local function hinged(front, rear, x, panel, pane)
    return door("hinge", rad(64), front[1], rear[1], x, {panel, pane})
end

-- Cars with coachwork name their joints themselves, see coachwork/models. A narrow post stays between two doors.
local function coach(s)
    local c, hull, list = s.coach, Body.hull(s), {}
    local belt = {c.belt, c.belt}
    for i, d in ipairs(c.doors) do
        local p = d.pane
        local from, to = i > 1 and 0.003 or 0, i < #c.doors and -0.003 or 0
        local top = {}
        for k = 0, 4 do
            local z = p[2] + from + (p[4]+to - p[2]-from)*k/4
            top[k+1] = {z, hull:lintel(z)}
        end
        local front, rear = {d.front[1] + from, d.front[2] + from}, {d.rear[1] + to, d.rear[2] + to}
        list[i] = hinged(front, rear, s.stripeX - 0.05, panel(front, rear, c.sill, belt, c.inner[1]),
            pane({p[1] + from, p[2] + from}, {p[3] + to, p[4] + to}, belt, c.rail and top or c.lintel, c.inner[2], c.inner[3], true))
    end
    return list
end

local function touring(s)
    local span, bottom, top = s.axle - s.arch, s.radius + 0.004, s.roofY - 0.095
    local inner, high = s.width - 0.148, s.width - (s.estate and 0.151 or 0.186) - 0.075
    local function belt(z) return s.sill + (s.waist - s.sill) * (z - s.cowl) / (s.screen - s.cowl) + 0.003 end
    local front = {-span + 0.031, math.max(-span + 0.024, s.cowl + 0.012)}
    local rear = {s.pillar - 0.034, s.pillar}
    local list = {hinged(front, rear, s.width - 0.04,
        panel(front, rear, bottom, {belt(front[2]), belt(rear[2])}, inner),
        pane({s.cowl + 0.135, s.header + 0.13}, {s.pillar - 0.05, s.pillar - 0.004}, {belt(s.cowl + 0.135), belt(s.pillar)},
            top, inner - 0.004, high))}
    if s.sport then return list end
    local tail = {span - 0.063, span - 0.016}
    local corner = s.estate and {1.205, 1.15} or {s.quarter - 0.04, s.hatch - 0.33}
    list[2] = hinged(rear, tail, s.width - 0.04, panel(rear, tail, bottom, {belt(rear[2]), belt(tail[2])}, inner),
        pane({s.pillar + 0.056, s.pillar + 0.1}, corner, {belt(s.pillar), belt(corner[1])}, top, inner - 0.004, high))
    return list
end

-- The seams of the taller cars stand upright up to the panel and lean above it.
local function utility(s, seams, belt, inner, panes, slide)
    local list = {}
    for i = 2, #seams do
        local front, rear, glass = seams[i-1], seams[i], panes[i-1]
        list[i-1] = hinged(front, rear, s.stripeX - 0.05, panel(front, rear, s.sill + 0.1, belt, inner),
            pane({glass[1], glass[2]}, {glass[4], glass[3]}, belt, glass[5], inner, glass[6]))
    end
    if slide then list[2].way, list[2].turn = "slide", 1.02 end
    return list
end

-- Without a roof the panel ends in the open, above the edge of the body.
local function open(s, inner)
    local front, rear = s.stripeZ - s.stripeLength/2 - 0.021, s.stripeZ + s.stripeLength/2 + 0.021
    local cut = panel({front, front}, {rear, rear}, 0.318, {1.06, 1.06}, inner)
    cut.top = s.stripeY + 0.33
    return {hinged({front}, {rear}, s.stripeX - 0.05, cut)}
end

local function wing(s)
    local front, rear, belt = {-0.74, -0.74}, {0.39, 0.39}, {0.806, 0.886}
    local list = {hinged(front, rear, s.stripeX - 0.05, panel(front, rear, 0.19, belt, 0.72),
        pane({-0.74, -0.15}, {0.35, 0.35}, belt, 1.25, 0.715, 0.64))}
    list[1].way, list[1].turn = "wing", rad(58)
    return list
end

local function lorry()
    local rear, belt = {-1.762, -1.762}, {1.6, 1.6}
    return {hinged({-3.06}, rear, 1.03, panel({-3.06, -3.06}, rear, 1.022, belt, 0.965),
        pane({-3.2, -3.03}, {-1.83, -1.83}, belt, 2.47, 0.93, 0.87))}
end

-- The cab of the truck and the sliding door to the sick bay on the right.
local function ambulance()
    local list = lorry()
    list[2] = door("slide", 1.02, -1.0, -0.06, 1.05, {panel({-1.0, -1.0}, {-0.06, -0.06}, 1.075, {2.78, 2.78}, 1.03)})
    list[2].only = 1
    return list
end

-- Two leaves per entrance, each turning around its own post.
local function bus()
    local list = {}
    for _, z in ipairs({{-3.84, -2.768}, {0.207, 1.581}}) do
        local middle = (z[1] + z[2]) / 2
        for i, half in ipairs({{z[1], middle}, {middle, z[2]}}) do
            local leaf = panel({half[1], half[1]}, {half[2], half[2]}, 0.46, {2.19, 2.19}, 1.035)
            list[#list+1] = door("leaf", rad(i == 1 and -84 or 84), half[1], half[2], 1.12, {leaf})
        end
    end
    return list
end

local builders = {
    coach, touring, touring, touring,
    function(s)
        return utility(s, {{-0.855,-0.898}, {0.135,0.174}, {0.861,1.036}}, {1.11, 1.11}, 0.815,
            {{-0.87, -0.46, 0.15, 0.08, 1.66, 0.74}, {0.19, 0.275, 1.075, 0.99, 1.66, 0.74}})
    end,
    function(s)
        return utility(s, {{-0.972,-1.052}, {0.244,0.256}}, {1.212, 1.212}, 0.855,
            {{-1.02, -0.68, 0.05, 0.08, 1.79, 0.77}})
    end,
    function(s)
        return utility(s, {{-1.032,-1.099}, {-0.169,-0.169}, {1.02,1.033}}, {1.025, 1.025}, 0.811,
            {{-1.06, -0.9, -0.27, -0.295, 1.69, 0.77}, {-0.165, -0.145, 0.935, 0.92, 1.69, 0.77}}, true)
    end,
    lorry, bus,
    function(s) return open(s, 0.708) end,
    function(s) return open(s, 0.708) end,
    [16] = wing, [17] = ambulance,
}

-- The doors of every model: those on the left from front to rear, then the same ones on the right. The bus has only
-- entrances on the right.
local shapes = {}
for kind, spec in ipairs(models) do
    local list = {}
    for side = kind == 9 and 1 or -1, 1, 2 do
        for _, d in ipairs(builders[kind] and builders[kind](spec) or {}) do
            if (d.only or side) == side then
                d.side, d.id = side, #list + 1
                list[#list+1] = d
            end
        end
    end
    shapes[spec] = list
end
return shapes
