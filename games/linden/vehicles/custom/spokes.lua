local Face = require("games.linden.vehicles.custom.face")
local beside, point, tau = Face.beside, Face.point, 2*math.pi
local flank = 0x3a4248
local Spokes = {}

-- Cross sections in shares of the half-width and of the thickness below the face. The round one is a cast arm, the
-- cut one has the flat face that a lathe leaves.
local sections = {
    round = {{-1,1}, {-1,0.34}, {-0.55,0.05}, {0.55,0.05}, {1,0.34}, {1,1}},
    cut = {{-1,1}, {-1,0.16}, {-0.82,0}, {0.82,0}, {1,0.16}, {1,1}},
    wire = {{-1,1}, {0,0}, {1,1}},
}

-- A smooth run through three stations. Each gives radius, half-width, offset to the side and depth.
local function station(root, middle, tip, t)
    local a, b, c = (1-t)*(1-2*t), 4*t*(1-t), t*(2*t-1)
    local row = {}
    for i = 1, 4 do row[i] = a*(root[i] or 0) + b*(middle[i] or 0) + c*(tip[i] or 0) end
    return row
end

-- An arm from the hub to the rim. "face" paints its front, "body" its rounded edges.
function Spokes.arm(w, a, root, middle, tip, kind, face, body, thickness, steps)
    local section, last = sections[kind], nil
    steps, thickness = steps or 4, thickness or 0.075
    for i = 0, steps do
        local s, row = station(root, middle, tip, i/steps), {}
        for j, p in ipairs(section) do row[j] = beside(s[4]-p[2]*thickness, s[1], a, s[3]+p[1]*s[2]) end
        if last then
            for j = 2, #section do
                local outside = j == 2 or j == #section
                local colour = kind == "wire" and face or outside and flank or kind == "cut" and j ~= 4 and body or face
                w:quad(last[j-1], row[j-1], row[j], last[j], colour)
            end
        end
        last = row
    end
end

-- One sector of a pressed dish with a hole in it. "depth" gives the face at any radius.
function Spokes.sector(w, a, count, hole, depth, face, rim)
    local half, r1, r2 = math.pi/count, hole.inner, w.tip
    local middle = hole.at
    local corners, edge, back = {}, {}, {}
    for i = 1, 12 do
        local t = (i-0.5)*tau/12
        local c, s = math.cos(t), math.sin(t)
        local stretch = 1/math.max(math.abs(c), math.abs(s))
        local r = c > 0 and middle+(r2-middle)*c*stretch or middle+(middle-r1)*c*stretch
        corners[i] = point(depth(r), r, a + half*s*stretch)
        local h = middle + hole.high*c
        edge[i] = beside(depth(h), h, a, hole.wide*s + (hole.lean or 0)*c)
        back[i] = {edge[i][1]-0.05, edge[i][2], edge[i][3]}
    end
    for i = 1, 12 do
        local j = i%12+1
        w:quad(corners[i], corners[j], edge[j], edge[i], face)
        w:quad(edge[i], edge[j], back[j], back[i], rim or flank)
    end
end

return Spokes
