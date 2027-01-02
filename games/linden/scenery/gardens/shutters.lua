local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local colors = M.palette(M.iron, {0x49675f, 0x537083, 0x885444, 0xb9b59f, 0x4c5c61})
local grey = M.iron + 0x515957

-- Worn bottom rail, finger pull and the rust streak below one hinge.
local function closed(k, paint, seed, height)
    k:box(0,2.39-height/2,-0.18, 3.99,height,0.10,paint)
    if k.detail == 2 then return end
    for i = 1, 5 do
        local y = i*0.41-0.085
        k:box(0,y,-0.119, 3.92,0.042,0.037,paint-0x121412)
        if k.detail == 0 then Paint.face(k,0,y+0.026,-0.115, 3.91,0.011,paint+0x101212) end
    end
    for _, x in ipairs({-1.42,-0.47,0.47,1.42}) do
        Paint.face(k,x,1.76,-0.122, 0.79,0.265,grey)
        Paint.face(k,x,1.76,-0.118, 0.707,0.19,0x26373c)
        if k.detail == 0 then Paint.face(k,x,1.799,-0.114, 0.706,0.103,0x40585c) end
    end
    if k.detail > 0 then return end
    k:box(0,0.095,-0.112, 3.92,0.09,0.055,grey)
    k:box(0,0.85,-0.096, 0.29,0.118,0.068,C.coal)
    k:box(0,0.864,-0.05, 0.23,0.038,0.048,C.tin)
    local x = 1.65-0.43*(seed%3)
    Paint.face(k,x,0.21,-0.122, 0.37,0.048,C.rust,-6)
    k:tri(x-0.08,0.214,-0.121, x-0.143,0.085,-0.121, x+0.04,0.214,-0.121,C.rust)
end

local function lifted(k, paint)
    k:box(0,2.47,-1.47, 3.86,0.097,2.49,paint)
    if k.detail == 2 then return end
    for i = 1, 5 do k:box(0,2.411,-i*0.434-0.23, 3.81,0.039,0.05,grey) end
end

-- Raised doors run inside the lintel. Tracks and tools stay beyond the passenger exit positions.
local function inside(k, seed)
    if k.detail == 2 then return end
    for side = -1, 1, 2 do
        k:box(side*1.94,2.474,-1.52, 0.085,0.115,2.79,grey)
        k:box(side*1.94,2.57,-2.79, 0.073,0.26,0.07,grey)
    end
    k:box(0,0.366,-6.287, 3.99,0.86,0.032,M.concrete+0x756f62)
    if k.detail > 0 then return end
    local x = seed%2 == 0 and -0.84 or 0.86
    k:box(x,1.77,-6.24, 1.48,0.114,0.106,C.oak)
    for i = -2, 2 do
        k:box(x+i*0.28,1.763,-6.141, 0.026,0.032,0.127,grey)
    end
    if seed%3 == 0 then
        for i = 0, 3 do k:loop(x,1.49,-6.13+i*0.024, 0.267,0.3,0.026,C.teal,true,12) end
        k:rod(x+0.252,1.45,-6.082, x+0.31,0.92,-6.09,0.024,C.teal)
        k:box(x+0.31,0.902,-6.091, 0.066,0.127,0.06,C.ochre)
    elseif seed%3 == 1 then
        k:rod(x,1.737,-6.158, x+0.16,0.21,-6.158,0.026,C.pine)
        k:box(x+0.16,0.22,-6.158, 0.54,0.096,0.115,C.clay)
        k:box(x+0.16,0.123,-6.157, 0.53,0.102,0.123,C.coal)
    else
        local board = k:at(x,1.23,-6.232)
        Paint.face(board,0,0,0, 0.93,0.8,C.wood)
        Paint.face(board,-0.09,0.02,0.009, 0.48,0.53,C.paper,4)
        Paint.face(board,0.19,0.14,0.014, 0.32,0.26,C.cream,-9)
        for i = 1, 4 do Paint.face(board,-0.12,0.22-i*0.072,0.018, 0.27,0.015,C.iron,4) end
    end
    Paint.face(k,-x,0.21,-6.266, 0.67,0.099,0x675e51,3)
end

local Shutters = {}

-- The door of a garage for rent in the frame of its upper edge. It just reaches the ground of every driveway and, when it
-- is up, ends behind the lintel.
function Shutters.panel(k, seed)
    local paint = colors[seed%#colors+1]
    k = k:at(0,-Shutters.edge,Shutters.gap)
    closed(k,paint,seed,Shutters.length)
    if k.detail < 2 then for i = 1, 5 do k:box(0,2.4-i*0.434,-0.255, 3.81,0.05,0.05,grey) end end
end
Shutters.edge, Shutters.gap, Shutters.length = 2.39, 0.18, 2.56

-- The door and everything around it. The door of a garage for rent moves, so it is drawn on its own.
function Shutters.draw(k, state, seed, index, moving)
    local paint = colors[seed%#colors+1]
    if state == "shut" then
        closed(k,paint,seed,2.94)
    else
        if not moving then lifted(k,paint) end
        inside(k,seed)
    end
    if k.detail == 2 then return end
    for side = -1, 1, 2 do
        k:box(side*1.966,1.02,-0.16, 0.082,2.82,0.226,grey)
    end
    if k.detail > 0 then return end
    k:box(0,2.546,0.032, 0.61,0.132,0.15,grey)
    k:box(0,2.526,0.105, 0.52,0.092,0.057,M.lit+0xe8dab1)
    Paint.face(k,1.46,2.53,0.007, 0.39,0.134,C.navy)
    for i = 1, index do Paint.face(k,1.32+i*0.073,2.54,0.013, 0.027,0.077,C.cream) end
end

return Shutters
