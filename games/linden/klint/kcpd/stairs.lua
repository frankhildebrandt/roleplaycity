local Site = require("games.linden.klint.kcpd.site")
local M = require("games.linden.scenery.materials")
local Lift = require("games.linden.klint.kcpd.lift")
local Stairs = {}
local stone,steel,brass = M.concrete+0xb8b3a5,0x243546,0xc3a36a
local pane,light = M.pane+0xc6dde2,0x01fff0cb
local first,turn,last = Site.start,Site.turn,Site.back
local width = Site.flightWidth
local mid,depth = (first+last)/2,last-first

-- Use the very same shaft cut for the finished floor, ceiling, collision and parking deck.
function Stairs.slab(box,x,y,z,w,h,d,color)
    local left,right,a,c = x-w/2,x+w/2,z-d/2,z+d/2
    box(x,y,(a+first)/2,w,h,first-a,color)
    box(x,y,(last+c)/2,w,h,c-last,color)
    box((left-width)/2,y,mid,-width-left,h,depth,color)
    box((right+width)/2,y,mid,right-width,h,depth,color)
end

function Stairs.build(b)
    local n = b.floor
    local h = n==3 and 3.28 or Site.heights[Site.above[n]]-b.y
    local plate = Lift.names[n]:sub(1,1)
    for s=-1,1,2 do
        b:wall(s*(width+0.02),h/2,mid,0.07,h,depth,pane)
        for j=0,4 do b:box(s*(width+0.02),h/2,first+j*depth/4,0.14,h,0.093,steel) end
        b:box(s*(width+0.02),0.12,mid,0.155,0.24,depth,steel)
        b:box(s*(width-0.02),h-0.18,mid,0.092,0.063,depth,light)
    end
    b:wall(0,h/2,last,2*width+0.14,h,0.14,stone)
    b:solid(0,h/2,(first+turn)/2,0.16,h,turn-first)
    b:box(0,h/2,first,0.19,h,0.16,steel)
    b:box(0,2.84,first-0.05,2*width+0.18,0.54,0.21,steel)
    if n~=4 then b:sign("STAIRS     /     "..plate,0,2.84,first-0.17,0.203,180) end
    b:box(0,2.57,first-0.05,2*width+0.18,0.035,0.22,brass)
    b:light(0,2.97,first-1,5.3,0xffe6c6,0.83)
    if n==3 then
        b:wall(0,h+0.02,mid,2*width+0.34,0.2,depth+0.34,steel)
        b:wall(width/2,1.3,first,width-0.05,2.6,0.1,pane)
        b:box(0,3.105,first,2*width+0.12,0.26,0.13,steel)
    else
        local y = h/2
        b:box(0,y-0.1,(turn+last)/2,2*width,0.2,last-turn,stone)
        b:box(0,y+1.55,last-0.084,2.48,1.33,0.067,steel)
        b:sign(plate.."   /   "..Lift.names[Site.above[n]]:sub(1,1),0,y+1.54,last-0.13,0.54,180)
        b:box(0,y+2.42,last-0.15,2.61,0.072,0.15,light)
        b:light(0,y+2.05,last-0.44,6.6,0xfff0d7,1.19)
    end
    if n==4 then
        local z = first-0.62
        b:wall(-width/2,1.24,z,width,2.48,0.14,steel)
        b:wall(0,3.47,z,2*width+0.12,2.04,0.19,steel)
        b:wall(0,1.23,z,0.38,2.46,0.26,steel)
        b:wall(width-0.09,1.23,z,0.23,2.46,0.26,steel)
        for s=-1,1,2 do b:wall((width+0.02)*s,2.25,z+0.31,0.14,4.5,0.62,steel) end
        local door = b:door(width/2,z,width-0.38,180,"steel")
        require("games.linden.klint.kcpd.access").fit(b,door,-0.23,z)
        b:box(0,2.84,z-0.12,2*width,0.5,0.092,0x182d3e)
        b:sign("STAIRS   /   B",0,2.84,z-0.18,0.203,180)
        b:box(0,2.558,z-0.16,2*width,0.031,0.046,brass)
        b:box(width/2,2.49,z-0.22,width-0.24,0.061,0.17,light)
        b:light(width/2,2.43,z-0.56,4.6,0xffedce,1.19)
        b:prop("kcpd_clock",-1.01,z-0.11,180,1.59)
        b:box(-width/2,0.48,z-0.09,width-0.09,0.17,0.052,brass)
    end
end

function Stairs.draw(k)
    local length = (turn-first)/Site.count
    for _,n in ipairs(Site.order) do
        if n==3 then break end
        for s=-1,1,2 do
            local function level(i)
                return Site.flight(n,s,first+(i-0.5)*length)
            end
            for i=1,Site.count do
                local y,z = level(i),first+(i-0.5)*length
                k:box(s*width/2,y-0.142,z,width-0.01,0.284,length,stone)
                k:box(s*width/2,y+0.003,z-s*(length/2-0.037),width-0.04,0.007,0.048,steel)
                if i%3==1 then
                    k:box(s*(width-0.023),y+0.19,z,0.048,0.063,0.21,light)
                    k:post(s*0.087,y-0.04,z,0.029,1.015,steel,nil,10)
                end
            end
            for _,x in ipairs({s*0.087,s*(width-0.13)}) do
                k:rod(x,level(1)+0.99,first+length/2,x,level(Site.count)+0.99,turn-length/2,0.043,brass,12)
            end
        end
    end
end

return Stairs
