local M = require("games.linden.scenery.materials")
local road = require("games.linden.klint.lanes.profile").road
local core, scar = M.concrete+0x72695b, M.concrete+0x948674

-- Cut into the bevel between two intact ends. Work from left to right as seen from the road.
return function(k,a,b,s,t,seed,face,lip,top)
    if s~=t then a,b=b,a end
    local function section(f,h,d)
        local x = (a+(b-a)*f)*s
        local y = 0.181-0.031*(d-0.042)/0.278
        return {{x,0.023,road*t},{x,h,road*t},{x,y,(road+d)*t},{x,0.15,(road+0.32)*t}}
    end
    local prev = section(0,0.149,0.042)
    local function span(next,edge)
        for i=1,3 do
            local p,q,r,u = prev[i],prev[i+1],next[i+1],next[i]
            local color = i==1 and face or i==2 and edge or top
            k:tri(p[1],p[2],p[3],q[1],q[2],q[3],r[1],r[2],r[3],color)
            k:tri(p[1],p[2],p[3],r[1],r[2],r[3],u[1],u[2],u[3],color)
        end
        prev = next
    end
    local at = 0.23+seed%9*0.06
    span(section(at-0.14,0.149,0.042),lip)
    span(section(at,0.083+seed%4*0.009,0.116+seed%5*0.016),core)
    span(section(at+0.07,0.104,0.091),scar)
    span(section(at+0.19,0.149,0.042),core)
    span(section(1,0.149,0.042),lip)
end
