local Lane = require("games.linden.klint.expressway.auxiliary")
local Width = require("games.linden.klint.expressway.width")
local Wharf = {paths={}}
local radius = Lane.wharf-Lane.ramp
local sin,cos,pi,abs = math.sin,math.cos,math.pi,math.abs

-- Separate slip roads leave the existing avenue open all the way to Pier Road.
function Wharf.height(x,z)
    if z<11604 or z>11686 then return end
    local u = abs(x-408)
    if z<=11648 then
        local y = 6*(z-11604)/44
        if abs(u-Lane.ramp)<=Width.half+Width.flare(y) then return y end
        return
    end
    local a,b = Lane.wharf-u,z-11648
    if a<0 then return end
    local d = a*a+b*b
    local half = Width.taper(a)
    if d>=(radius-0.04-half)^2 and d<=(radius+0.02+half)^2 then
        return math.min(9,6+math.atan2(b,a)*9/pi)
    end
end

function Wharf.build(emit)
    for s=-1,1,2 do
        local path,last = {}
        local function point(x,y,z,dx,dz,bank)
            local half = Width.taper(Lane.wharf-x)
            local p = {x=408+s*x,y=y,z=z,dx=-s*dx,dz=dz,half=half,run=z-11604,bank=44}
            if last then
                local a,b = last,p
                if s>0 then a,b = b,a end
                emit({a=a,b=b,bank=bank,clear=true,reflect=#path%3==0,arrow=#path==15})
            end
            last = p
            if s<0 then path[#path+1] = p else table.insert(path,1,p) end
        end
        for i=0,22 do point(Lane.ramp,6*i/22,11604+2*i,1,0,true) end
        for i=1,24 do
            local t = i*pi/48
            point(Lane.wharf-radius*cos(t),math.min(9,6+3*i/16),11648+radius*sin(t),cos(t),sin(t),false)
        end
        Wharf.paths[#Wharf.paths+1] = path
    end
end

return Wharf
