-- The sick bay. Its lining is made of panels, so that people see it through the open doors.
local Body = require("games.linden.vehicles.coachwork.body")
local Seats = require("games.linden.vehicles.coachwork.seats")
local Shape = require("games.linden.vehicles.transit.ambulance.shape")
local face = require("games.linden.vehicles.transit.bodywork").face
local quad = require("games.linden.vehicles.surfaces").quad
local Ward = {seatX = -0.8, seats = {0.3, 1.75}}
local lining, seam, linoleum, steel, dark = 0xe4e7e1, 0xb9c1bd, 0x6f8d8e, 0x93a2a5, 0x243138
local leather, cloth, lamp, frosted = 0x184e55, 0x1f5f66, 0x01f4f6ee, 0xc9dcdd
local front, rear, low, high = -1.205, 3.41, 1.06, 2.84
local side, middle, tall = 1.0795, (front+rear)/2, (low+high)/2

-- The attendants sit on folding seats with a belt, which face the front.
local function seat(g, body, y, z)
    local x = Ward.seatX
    local function cushion(from, to, up) Seats.cushion(body, from, to, up, leather, cloth, true) end
    cushion({x,y+0.43,z+0.24, 0.23,0.05}, {x,y+0.435,z-0.2, 0.22,0.045}, {1,0})
    cushion({x,y+1.08,z+0.3, 0.2,0.045}, {x,y+0.5,z+0.25, 0.22,0.05}, {0.1,-1})
    cushion({x,y+1.27,z+0.31, 0.13,0.04}, {x,y+1.11,z+0.295, 0.14,0.045}, {0.1,-1})
    g:box(x,y+0.19,z+0.05, 0.12,0.38,0.2,steel)
    g:box(x,y+0.02,z+0.05, 0.36,0.04,0.34,steel)
    if body.near then
        for s = -1, 1, 2 do g:box(x+s*0.245,y+0.56,z+0.05, 0.03,0.03,0.34,dark) end
        g:box(x+0.1,y+0.78,z+0.19, 0.045,0.62,0.006,0xd9652f, 0,0.08,0.26)
    end
end

-- Cupboards below and above a worktop line the wall beside the stretcher.
local function cupboards(g, y, accent, near)
    g:box(0.93,y+0.45,1.85, 0.26,0.9,2.7,lining)
    g:box(0.91,y+0.92,1.85, 0.3,0.04,2.74,accent)
    g:box(0.9,y+1.56,1.45, 0.34,0.36,3.3,lining)
    if not near then return end
    for i = 0, 3 do
        local z = 0.85+0.67*i
        g:box(0.795,y+0.25,z, 0.012,0.36,0.62,0xd3dad5)
        g:box(0.795,y+0.64,z, 0.012,0.36,0.62,0xd3dad5)
        for _, h in ipairs({0.38, 0.77}) do g:box(0.785,y+h,z, 0.02,0.022,0.2,steel) end
        g:box(0.725,y+1.56,0.22+0.82*i, 0.012,0.3,0.77,0x9fb9bb)
        g:box(0.717,y+1.45,0.22+0.82*i, 0.012,0.02,0.16,steel)
    end
    g:box(0.765,y+0.955,1.85, 0.014,0.04,2.74,steel)
end

-- The monitor, the ventilator, the oxygen and the boxes for gloves above the worktop.
local function equipment(g, y)
    g:box(0.9,y+1.12,1.25, 0.18,0.27,0.36,0x2c3a40)
    g:box(0.805,y+1.14,1.25, 0.014,0.19,0.29,0x10181b)
    for i, line in ipairs({{0.07, 0x0178e3a8}, {0.01, 0x0161b9e8}, {-0.05, 0x01e8c15a}}) do
        g:box(0.796,y+1.14+line[1],1.24, 0.004,0.012,0.2-0.03*i,line[2])
    end
    g:tube(0.98,y+1.0,1.25, 0.98,y+1.14,1.25, 0.022,0.022,8,steel)
    g:box(0.88,y+1.05,1.75, 0.24,0.2,0.3,0xd9652f)
    g:box(0.755,y+1.07,1.75, 0.012,0.09,0.18,0x2c3a40)
    g:tube(0.9,y+0.94,2.5, 0.9,y+1.28,2.5, 0.07,0.07,12,0xe9ece8)
    g:oval(0.9,y+1.3,2.5, 0.05,0.05,0.05,8,0x2f6fa8)
    for i = 0, 2 do
        g:box(1.0,y+1.02+0.1*i,2.95, 0.1,0.09,0.24,({0x8fb7c9, 0xa9c9a4, 0xd9b9a0})[i+1])
        g:box(0.948,y+1.02+0.1*i,2.95, 0.004,0.03,0.12,0xf4f6ee)
    end
    g:box(-0.98,y+0.28,-0.55, 0.16,0.4,0.42,0xd23b2c)
    g:box(-0.895,y+0.28,-0.55, 0.012,0.26,0.3,0x8f2a20)
    g:tube(-1.0,y+0.06,-0.95, -1.0,y+0.42,-0.95, 0.06,0.06,12,0xc7312b)
end

-- Seams divide the panels of the wall. Rails carry hooks, lamps line the ceiling.
local function trimmings(g, y)
    for s = -1, 1, 2 do
        for _, z in ipairs({-0.06, 1.1, 2.9}) do face(g, s*(side-0.002),tall,z, 0.008,high-low,seam,-s) end
    end
    g:box(-side+0.02,y+1.16,1.9, 0.03,0.045,2.6,steel)
    g:tube(-0.14,2.79,-0.2, -0.14,2.79,2.9, 0.016,0.016,6,steel)
    for _, z in ipairs({-0.2, 1.35, 2.9}) do g:tube(-0.14,2.79,z, -0.14,2.84,z, 0.01,0.01,5,steel) end
    for _, z in ipairs({0.9, 2.1}) do
        g:tube(0.3,2.84,z, 0.3,2.62,z, 0.008,0.008,5,steel)
        g:tube(0.27,2.6,z, 0.33,2.6,z, 0.008,0.008,5,steel)
    end
    g:tube(0.3,2.44,0.9, 0.3,2.59,0.9, 0.032,0.026,8,0xdfe9ee)
    g:box(0.33,y+0.006,1.72, 0.5,0.012,2.1,0x9aa7a8)
    for s = -1, 1, 2 do g:box(0.33+s*0.25,y+0.02,1.72, 0.03,0.03,2.1,steel) end
    g:tube(0.985,y+0.2,3.3, 0.985,y+1.2,3.3, 0.015,0.015,6,0xe3a33a)
end

-- Walls, floor and ceiling. Posts close the gap between the lining and the metal at the doors.
local function room(g, near)
    for s = -1, 1, 2 do
        face(g, s*side,tall,middle, rear-front,high-low,lining,-s)
        quad(g, {s*side,low,rear-0.02}, {s*1.06,low,rear+0.03}, {s*1.06,high,rear+0.03}, {s*side,high,rear-0.02}, lining)
        quad(g, {s*side,high,rear-0.02}, {s*1.06,high,rear+0.03}, {s*1.06,low,rear+0.03}, {s*side,low,rear-0.02}, lining)
        local b = Shape.box.coach
        for _, place in ipairs(b.windows) do
            if s > 0 or not place.right then
                face(g, s*(side-0.0015),(b.window.low+b.window.high)/2,place[1], 2*b.window.half-0.06,b.window.high-b.window.low-0.06,frosted,-s)
            end
        end
        if near then g:box(s*0.66,high-0.004,1.1, 0.14,0.016,3.9,lamp) end
    end
    if not near then g:box(0,high-0.004,1.1, 0.2,0.016,3.6,lamp) end
    quad(g, {-side,low,front}, {side,low,front}, {side,high,front}, {-side,high,front}, lining)
    quad(g, {-side,high,front}, {side,high,front}, {side,high,rear}, {-side,high,rear}, lining)
    g:box(0,1.03,(front+3.43)/2, 2.16,0.06,3.43-front,linoleum)
    g:box(0,2.845,3.405, 2.13,0.03,0.05,lining)
    if not near then return end
    for _, z in ipairs({-1.03, -0.03}) do g:box(1.075,tall+0.04,z, 0.08,1.73,0.05,steel) end
    for _, y in ipairs({1.05, 2.805}) do g:box(1.075,y,-0.53, 0.08,0.045,0.96,steel) end
end

function Ward.build(g, spec, accent, level)
    local y, near = spec.floorY, level == 0
    room(g, near)
    local body = Body.new(g, Shape.box, level, lining, accent)
    for _, z in ipairs(Ward.seats) do seat(g, body, y, z) end
    cupboards(g, y, accent, near)
    if not near then return end
    equipment(g, y)
    trimmings(g, y)
end

return Ward
