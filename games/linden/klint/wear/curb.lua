local M = require("games.linden.scenery.materials")
local road = require("games.linden.klint.lanes.profile").road
local core, scar = M.concrete+0x72695b, M.concrete+0x948674
local tyre = M.wear+0x554f46

-- A tyre scrape tapers to a point at either end. Split the face itself to avoid a second skin.
local function band(k,x,u,z,lo,hi,a,b,color)
    if hi>lo then k:tri(x,lo,z, x,hi,z, u,b,z,color) end
    if b>a then k:tri(x,lo,z, u,b,z, u,a,z,color) end
end

-- Cut into the bevel between two intact ends. Work from left to right as seen from the road.
return function(k,a,b,s,t,seed,face,lip,top)
    if s~=t then a,b=b,a end
    local front,back = road*t,(road+0.32)*t
    local x,y,z = a*s,0.149,(road+0.042)*t
    local cap,width = 0.181,0
    local function span(f,h,d,edge,mark)
        local u,v,w = (a+(b-a)*f)*s,0.181-0.031*(d-0.042)/0.278,(road+d)*t
        if width+mark>0 then
            local left,right = math.min(0.107,y-0.009),math.min(0.107,h-0.009)
            band(k,x,u,front,0.023,left-width,0.023,right-mark,face)
            band(k,x,u,front,left-width,left,right-mark,right,tyre)
            band(k,x,u,front,left,y,right,h,face)
        else
            band(k,x,u,front,0.023,y,0.023,h,face)
        end
        k:tri(x,y,front, x,cap,z, u,v,w,edge)
        k:tri(x,y,front, u,v,w, u,h,front,edge)
        k:tri(x,cap,z, x,0.15,back, u,0.15,back,top)
        k:tri(x,cap,z, u,0.15,back, u,v,w,top)
        x,y,z,cap,width = u,h,w,v,mark
    end
    local at = 0.23+seed%9*0.06
    local rub = math.floor(seed/11)%3==0 and 0 or 0.018+seed%4*0.004
    span(at-0.14,0.149,0.042,lip,rub*0.42)
    span(at,0.083+seed%4*0.009,0.116+seed%5*0.016,core,rub)
    span(at+0.07,0.104,0.091,scar,rub*0.71)
    span(at+0.19,0.149,0.042,core,0)
    span(1,0.149,0.042,lip,0)
end
