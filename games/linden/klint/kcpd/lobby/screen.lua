local M = require("games.linden.scenery.materials")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local clear, frame = M.pane+0xd8e7e9, M.lacquer+0x202c34

local function pane(b,a,c)
    local x,w = (a+c)/2,c-a
    b:wall(x,2.13,12,w,4.26,0.023,clear)
    b:box(x,0.102,12,w,0.204,0.134,frame)
    for _,y in ipairs({1.08,1.15}) do b:box(x,y,12,w,0.024,0.028,F.brass) end
    b:box(a,2.13,12,0.076,4.26,0.15,frame)
end

-- Keep the public waiting area and restrooms outside the controlled corridor.
return function(b)
    pane(b,-7,-5.1)
    pane(b,-5.1,-3.15)
    pane(b,-3.15,-1.2)
    pane(b,1.2,2.6)
    pane(b,2.6,4)
    b:box(4,2.13,12,0.092,4.26,0.16,frame)
    b:box(0,3.54,12,2.4,1.42,0.024,clear)
    b:box(-1.5,2.55,12,11,0.14,0.18,frame)
    for side=-1,1,2 do
        b:box(side*1.2,2.13,12,0.125,4.26,0.22,frame)
        b:box(side*1.2,1.27,11.878,0.03,2.54,0.03,F.brass)
        b:box(side*1.22,1.33,12+0.15*side,0.16,0.32,0.11,F.navy)
        b:box(side*1.22,1.42,12+0.21*side,0.097,0.022,0.019,0x0169efc6)
    end
    b:box(0,2.69,12,2.46,0.45,0.25,F.navy)
    b:sign("STAFF ACCESS",0,2.69,11.86,0.163,180)
    b:door(0,12,2.4,180,"steel")
end
