local Kit = require("games.linden.scenery.buildings.kit")
local Wall = require("games.linden.scenery.buildings.wall")
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local suites = Rooms.plan({frontage={kind="hotel"}})
local steel = M.iron+0x303436

local function curtain(k,s,w,d,low,top,rows)
    local rise = (top-low)/rows
    for side=-1,1,2 do
        for axis=1,2 do
            local width,z = axis==1 and w or d,side*(axis==1 and d or w)/2
            local wall = Wall.new(k,width,z,M.exterior(M.concrete)+s.face,axis==2)
            wall.bottom=low
            local count = math.floor(width/(k.detail<2 and 2.85 or 4.1))
            local spacing = width/count
            for i=1,rows do
                local seed,guests = 113*i+s.x+axis*11+19*side,{}
                wall:row(low+(i-0.5)*rise,rise*(s.index==1 and 0.63 or 0.8),count,spacing,
                    spacing*(s.index==3 and 0.93 or 0.79),function(_,j)
                        return Rooms.tint(suites,seed+math.floor(j*7),guests)
                    end)
            end
            wall:fill(top)
        end
    end
end

-- Real, clear windows wrap the guest stack. The opaque bands hide the slab edges.
local function crown(k,s,roof)
    local w,d,low = s.width,s.depth,s.heights[1]
    local h,count = roof-low,s.rooms/2
    local span = (w-4.62)/count
    for side=-1,1,2 do
        local z = side*d/2
        k:box(side*(w/2+0.07),low+h/2,0,0.15,h,d,s.face)
        k:box(2.09-w/2,low+h/2,z,4.62,h,0.28,s.face)
        for i=0,count do
            local x = 4.4-w/2+i*span
            k:box(x,low+h/2,z,0.53,h,0.45,s.face)
            k:box(x,low+h/2,z+side*0.24,0.074,h,0.07,s.trim)
            if i<count then k:box(x+span/2,low+h/2,z,0.082,h,0.18,steel) end
        end
        for _,y in ipairs(s.heights) do
            k:box(0,y+0.36,z,w,0.9,0.33,s.face)
            k:box(0,y+0.84,z,w,0.075,0.43,s.trim)
            k:box(0,y+2.99,z,w,0.42,0.34,s.tint)
            k:box(2.09,y+1.82,z,w-4.62,1.98,0.02,M.pane+0xbcced2)
        end
    end
end

local function signet(k,s,x,z)
    if s.index==1 then
        k:box(x,3.15,z,0.74,0.086,0.052,s.trim)
        for i=-1,1 do k:box(x+i*0.24,3.38,z,0.11,0.5-0.19*math.abs(i),0.05,s.trim) end
    elseif s.index==2 then
        for i=-1,1 do k:box(x+0.16*i,3.42,z,0.08,0.51,0.056,s.trim,-0.52) end
    else
        for i=0,3 do k:box(x,3.4,z,0.057,i%2==0 and 0.76 or 0.52,0.054,s.trim,i*math.pi/4) end
    end
end

return function(g,cell,s,detail)
    local k = Kit.new(g,{x=s.x-cell.x,y=0,z=s.z-cell.z,facing=1,kind="block"},detail)
    local w,d,h = s.width,s.depth,s.h
    if detail>=2 then k:box(0,1.91,0,s.w,4.42,s.d,s.tint) end
    if s.podium>5 then
        curtain(k,s,s.w,s.d,4.12,s.podium-0.31,s.first-s.rows+5)
        k:box(0,s.podium-0.155,0,s.w+0.38,0.31,s.d+0.38,s.tint)
    end
    local roof = h-0.39
    local rows = detail<2 and s.rows-6 or s.rows
    curtain(k,s,w,d,s.podium,s.podium+rows*s.pitch,rows)
    if detail<2 then crown(k,s,roof) end
    k:box(0,h-0.195,0,w+0.52,0.39,d+0.52,steel)
    k:box(0,h+1.61,0,w*0.63,3.22,d*0.53,s.tint)
    k:box(0,h+3.26,0,w*0.65,0.18,d*0.54,s.trim)
    for side=-1,1,2 do
        for i=0,s.index+1 do
            local offset=i/(s.index+1)-0.5
            k:box(side*w/2,(s.podium+roof)/2,offset*(d-0.45),0.48,roof-s.podium,0.53,s.tint)
        end
        if s.index>1 then
            local x = side*0.27*w
            k:tube(x,h+3.31,0,x,h+14,0,0.26,0.083,7,steel)
            k:box(x,h+14.09,0,0.19,0.19,0.19,0x01ff5835)
        end
    end
    if detail>=2 then return end
    local z = -s.d/2
    k:box(0,3.4,z-0.93,9.82,0.85,2.09,s.tint)
    k:box(0,3.01,z-0.95,9.93,0.063,2.16,s.trim)
    if s.serif then
        k:box(0,4.78,z-0.18,10.64,1.42,0.44,s.tint)
        for side=-1,1,2 do
            k:box(0,4.78+side*0.66,z-0.415,10.68,0.063,0.05,s.trim)
            signet(k,s,side*3.97,z-2.013)
        end
    else
        signet(k,s,3.97,z-2.013)
    end
    for side=-1,1,2 do
        k:box(side*4.49,3.92,z-0.88,0.08,0.09,1.94,s.trim,0,0.32)
        k:box(side*2.83,1.5,z-0.04,0.27,3,0.49,s.tint)
        k:box(side*2.83,1.65,z-0.31,0.092,1.85,0.06,0x01ffda91)
    end
    for i=-6,6 do k:box(i*0.73,2.947,z-1.63,0.17,0.05,0.2,0x01ffedca) end
end
