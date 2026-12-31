local Roads = require("games.linden.klint.lanes.roads")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local Profile = require("games.linden.klint.lanes.profile")
local Markings = {}
local white,amber = M.chalk+0xbfb9a6,M.chalk+0xbf913b
local min,max = math.min,math.max
local half,first = Profile.road,Profile.lamp
local full = {{first,48}}
local lanes = {}
for _,r in ipairs(Roads.build()) do
    if r.path then lanes[#lanes+1]=r end
end

-- Reserve the whole crossing at oblique joins. Both halves must agree even if only
-- one kerb is interrupted, as on Pier Road and at the mouth of Exchange Slip.
function Markings.arm(x,z,dx,dz)
    local u,v = x+48*dx,z+48*dz
    local nearby = Roads.near(lanes,{
        left=min(x,u)-half,right=max(x,u)+half,top=min(z,v)-half,bottom=max(z,v)+half,
    })
    if #nearby==0 then return full end
    local spans,start = {}
    for i=first,48,0.5 do
        local clear = true
        for side=0.5-half,half-0.5,half-0.5 do
            local _,gap = Roads.clearance(nearby,x+i*dx-side*dz,z+i*dz+side*dx)
            if gap<0.7 then clear=false break end
        end
        if clear then
            start=start or i
        elseif start then
            spans[#spans+1]={start,i-0.5}
            start=nil
        end
    end
    if start==first then return full end
    if start then spans[#spans+1]={start,48} end
    return spans
end

-- Local +Z is the right side when travelling along +X, including rotated streets.
function Markings.crossing(k,s,t,controlled)
    for i=0,5 do Paint.sheet(k,Profile.crossing*s,0.041,(0.57+i*1.14)*t,3,0.54,white) end
    if controlled and s~=t then Paint.sheet(k,Profile.stop*s,0.041,3.69*t,0.36,6.82,white) end
end

-- Two lanes run in each direction between the centre line and the edge line at the kerb.
function Markings.draw(k,s,t,cuts,arcade,spans,controlled)
    if spans[1] and spans[1][1]==first and spans[1][2]>=Profile.stop+0.4 then
        Markings.crossing(k,s,t,controlled)
    end
    for _,span in ipairs(spans) do
        local lo,hi = max(Profile.stop+0.9,span[1]),span[2]
        if not arcade and hi-lo>0.5 then
            Paint.sheet(k,(lo+hi)*s/2,0.04,0.156*t,hi-lo,0.105,amber)
        end
        for _,cut in ipairs(cuts or full) do
            local a,b = max(lo,cut[1]),min(hi,cut[2])
            if b-a>0.5 then Paint.sheet(k,(a+b)*s/2,0.04,(half-0.41)*t,b-a,0.094,white) end
            if k.detail<2 and not arcade then
                for u=17,41,8 do
                    if u-1.95>=a and u+1.95<=b then Paint.sheet(k,u*s,0.04,3.65*t,3.9,0.09,white) end
                end
            end
        end
    end
end

return Markings
