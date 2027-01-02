local carbon, vinyl, cloth, soft, yellow = 0x1a2327, 0x31434b, 0x47616d, 0x3b4a50, 0xf2b01e
local backlit = 0x3f000000
-- The place of the driver behind a half-high wall: an air-sprung seat, a curved dashboard around the dials that the
-- fleet adds, the ticket machine and the reader for cards.
local Cabin = {}

local function seat(body)
    local g, s = body.g, body.spec
    local x, y, z = s.seatX, s.seatY, s.seatZ
    g:box(x,y+0.775,z+0.18, 0.5,0.64,0.13,vinyl, 0,0.12)
    g:box(x,y+1.215,z+0.225, 0.31,0.2,0.11,cloth, 0,0.09)
    if not body.near then return end
    g:box(x,y+0.1,z-0.03, 0.36,0.2,0.4,carbon)
    g:box(x,y+0.33,z-0.085, 0.52,0.13,0.5,vinyl)
    g:box(x,y+0.4,z-0.094, 0.42,0.06,0.48,cloth)
    g:box(x,y+0.79,z+0.112, 0.37,0.54,0.03,cloth, 0,0.12)
    for side = -1, 1, 2 do
        g:box(x+side*0.235,y+0.75,z+0.12, 0.07,0.52,0.1,vinyl, 0,0.12,side*0.045)
        g:box(x+side*0.235,y+0.43,z-0.09, 0.06,0.07,0.44,vinyl)
        g:tube(x+side*0.08,y+1.07,z+0.21, x+side*0.08,y+1.13,z+0.215, 0.009,0.009,6,0x9aa6a8)
    end
    g:box(x-0.3,y+0.62,z-0.02, 0.055,0.05,0.32,carbon)
end

-- The board bends around the wheel: each station names X beside the seat and how far its edge lies before the driver.
local function dashboard(body)
    local s = body.spec
    local x, y, z = s.seatX, s.seatY, s.seatZ
    local rows, hull = {}, body.hull
    for i, p in ipairs({{-0.45,-0.5}, {-0.36,-0.64}, {-0.2,-0.68}, {0.2,-0.68}, {0.36,-0.64}, {0.52,-0.52}, {0.62,-0.5}}) do
        local u, edge = x+p[1], z+p[2]
        local wall = hull:at("wall", hull:across(-1, math.abs(u)), y+0.84, 0.07)[3]
        rows[i] = {{u,y+0.5,edge-0.12}, {u,y+0.79,edge-0.02}, {u,y+0.835,edge}, {u,y+0.865,edge-0.02}, {u,y+0.9,edge-0.16}, {u,y+0.84,wall}, {u,y+0.5,wall}}
    end
    body:grid(rows, function(_, k) return k == 2 and yellow or k > 3 and soft or vinyl end, true, true)
    body:fill({rows[7][1], rows[7][7], rows[7][6], rows[7][5], rows[7][4], rows[7][3], rows[7][2], rows[7][1]}, vinyl, true, true)
end

-- A hood shades the dials. The space before them stays free for the needles and the wheel.
local function binnacle(body)
    local g, s = body.g, body.spec
    local x, y, z = s.seatX, s.seatY, s.seatZ
    g:box(x,y+0.935,z-0.755, 0.42,0.17,0.13,carbon)
    g:box(x,y+1.033,z-0.7, 0.45,0.02,0.2,soft, 0,0.07)
    for side = -1, 1, 2 do g:box(x+side*0.222,y+0.945,z-0.7, 0.014,0.17,0.17,soft) end
    g:tube(x,y+0.82,z-0.72, x,y+0.955,z-0.45, 0.05,0.042,9,carbon)
    for side = -1, 1, 2 do
        for i = 0, 3 do
            g:box(x+side*(0.27+i*0.034),y+0.9,z-0.735+i*0.012, 0.026,0.03,0.012,
                i == 1 and side > 0 and backlit + 0xe0452c or backlit + 0xb9c6c4, 0,-0.5)
        end
    end
    g:tube(x+0.05,y+0.9,z-0.5, x+0.24,y+0.93,z-0.53, 0.009,0.011,6,carbon)
    g:tube(x-0.05,y+0.9,z-0.5, x-0.24,y+0.93,z-0.53, 0.009,0.011,6,carbon)
end

local function machines(body)
    local g, s = body.g, body.spec
    local x, y, z = s.seatX + 0.57, s.seatY, s.seatZ
    g:box(x,y+0.995,z-0.66, 0.27,0.21,0.07,carbon, -0.35,-0.2)
    g:box(x-0.013,y+0.998,z-0.625, 0.225,0.15,0.006,backlit + 0x2b7d86, -0.35,-0.2)
    g:box(x,y+0.9,z-0.68, 0.06,0.12,0.06,vinyl)
    g:tube(x+0.2,0.4,z-0.42, x+0.2,1.34,z-0.42, 0.022,0.022,9,yellow)
    g:box(x+0.215,1.42,z-0.42, 0.075,0.25,0.15,carbon, 0,0,0.12)
    g:box(x+0.256,1.45,z-0.42, 0.006,0.1,0.11,backlit + 0x3fa08f, 0,0,0.12)
    g:box(x+0.25,1.36,z-0.42, 0.008,0.03,0.07,yellow, 0,0,0.12)
end

-- The wall behind the driver with a tinted pane, and the low door towards the entrance.
local function screen(body)
    local g, s = body.g, body.spec
    local x = s.seatX
    g:box(x+0.05,0.94,-2.755, 0.98,1.08,0.04,vinyl)
    g:box(s.seatX+0.53,0.74,-3.1, 0.035,0.68,0.66,vinyl)
    g:box(x+0.02,0.47,-3.3, 1.0,0.14,1.15,soft)
    if not body.near then return end
    g:box(x+0.05,1.85,-2.755, 0.94,0.72,0.012,0x3e9fb4b6)
    g:box(x+0.05,1.49,-2.755, 0.98,0.03,0.05,yellow)
    g:tube(s.seatX+0.53,0.4,-2.755, s.seatX+0.53,2.61,-2.755, 0.0175,0.0175,9,yellow)
    g:tube(s.seatX+0.53,1.09,-2.77, s.seatX+0.53,1.09,-3.42, 0.015,0.015,8,yellow)
end

function Cabin.build(body)
    seat(body)
    screen(body)
    dashboard(body)
    if not body.near then return end
    binnacle(body)
    machines(body)
end

return Cabin
