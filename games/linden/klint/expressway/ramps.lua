local Wharf = {paths={}}
local sin,cos,pi,abs = math.sin,math.cos,math.pi,math.abs

-- Separate slip roads leave the existing avenue open all the way to Pier Road.
function Wharf.height(x,z)
    if z<11604 or z>11685 then return end
    local u = abs(x-408)
    if z<=11648 then
        if abs(u-15)<=2.2 then return 6*(z-11604)/44 end
        return
    end
    local a,b = 49.4-u,z-11648
    if a<0 then return end
    local d = a*a+b*b
    if d>=32.16^2 and d<=36.62^2 then
        return math.min(9,6+math.atan2(b,a)*9/pi)
    end
end

function Wharf.build(emit)
    for s=-1,1,2 do
        local path,last = {}
        local function point(x,y,z,dx,dz,bank,clear)
            local p = {x=408+s*x,y=y,z=z,dx=-s*dx,dz=dz}
            if last then
                local a,b = last,p
                if s>0 then a,b = b,a end
                emit({a=a,b=b,bank=bank,clear=clear,reflect=#path%3==0})
            end
            last = p
            if s<0 then path[#path+1] = p else table.insert(path,1,p) end
        end
        for i=0,22 do point(15,6*i/22,11604+2*i,1,0,true,true) end
        for i=1,24 do
            local t = i*pi/48
            point(49.4-34.4*cos(t),math.min(9,6+3*i/16),11648+34.4*sin(t),cos(t),sin(t),false,i<=16)
        end
        Wharf.paths[#Wharf.paths+1] = path
    end
end

return Wharf
