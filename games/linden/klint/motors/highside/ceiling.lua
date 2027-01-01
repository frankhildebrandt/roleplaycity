local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local Machine = require("games.linden.klint.motors.highside.machine")
local Ceiling = {}
local duct = M.iron+0x9aa4a5

-- A spiral duct along X. Collars cover the joints, grilles blow down into the hall.
function Ceiling.duct(k,y,w)
    k:rod(-w/2,y,0,w/2,y,0,0.24,duct,k.detail==0 and 20 or 10)
    for s=-1,1,2 do k:rod(s*w/2,y,0,s*(w/2+0.02),y,0,0.25,P.iron,k.detail==0 and 20 or 10) end
    if k.detail>0 then return end
    local n = math.floor(w/2.3)
    for i=0,n do
        local x = (i/n-0.5)*(w-0.3)
        k:rod(x-0.03,y,0,x+0.03,y,0,0.252,duct,20)
        if i%2==0 then k:rod(x,y+0.24,0,x,6.38,0,0.008,P.steel,5) end
    end
    for i=0,n-1,2 do
        local x = ((i+0.5)/n-0.5)*(w-0.3)
        k:box(x,y-0.235,0,0.6,0.05,0.22,P.iron)
        for j=-4,4 do k:box(x+j*0.06,y-0.262,0,0.035,0.006,0.18,P.black) end
    end
end

-- A long work light hangs on two wires over a lift.
function Ceiling.tube(k,y,length)
    k:box(0,y+0.03,0,length,0.06,0.13,P.iron)
    k:box(0,y-0.004,0,length-0.08,0.014,0.085,0x01fff4de)
    for s=-1,1,2 do k:rod(s*(length/2-0.2),y+0.06,0,s*(length/2-0.2),6.38,0,0.005,P.black,4) end
end

function Ceiling.reel(k)
    k:rod(-0.17,5.5,0,0.17,5.5,0,0.3,P.ink,18)
    for s=-1,1,2 do
        k:rod(s*0.17,5.5,0,s*0.2,5.5,0,0.4,P.iron,20)
        k:box(s*0.24,5.94,0,0.04,0.88,0.1,P.iron)
    end
end

-- The exhaust hose winds off the reel and ends in a rubber funnel at the silencer.
function Ceiling.hose(k,x,y,z)
    local last
    for i=0,12 do
        local t = i/12
        local u,v,w = x*t*t,5.3+(y-5.3)*t,0.28+(z-0.28)*t*t
        if last then k:rod(last[1],last[2],last[3],u,v,w,0.052,i%2==0 and 0x2b3034 or 0x343a3e,8) end
        last = {u,v,w}
    end
    k:tube(x,y+0.03,z,x,y-0.1,z-0.08,0.055,0.095,12,P.rubber)
end

-- The house sign in full size: a machine on its rear wheel, held by four chains.
function Ceiling.wheelie(k)
    Machine.draw(k,0,34,0xd9561f,0xe9e0cc)
    for s=-1,1,2 do
        for _,p in ipairs({{-0.35,0.13,1,-0.05},{1.2,0.12,0.31,0.95}}) do
            k:box(s*0.3,2.86,p[1],0.1,0.14,0.1,P.iron)
            k:rod(s*0.3,2.8,p[1],s*p[2],p[3],p[4],0.008,P.chrome,5)
        end
    end
end

-- Five spots on a track, all tilted towards local +Z.
function Ceiling.track(k,y,w)
    k:box(0,y,0,w,0.04,0.05,P.black)
    for s=-1,1,2 do k:rod(s*(w/2-0.3),y,0,s*(w/2-0.3),6.38,0,0.006,P.black,4) end
    for i=-2,2 do
        local x = i*w/5
        k:rod(x,y-0.02,0,x,y-0.1,0,0.012,P.black,6)
        k:tube(x,y-0.06,-0.05,x,y-0.2,0.11,0.05,0.06,12,P.black)
        k:tube(x,y-0.196,0.105,x,y-0.204,0.115,0.05,0.05,12,0x01fff0d6)
    end
end

return Ceiling
