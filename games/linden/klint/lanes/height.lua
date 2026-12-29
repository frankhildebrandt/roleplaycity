local Surface = require("games.linden.klint.lanes.surface")
local Buckets = require("engine.world.buckets")
local patches = Buckets.new(4)
local min,max = math.min,math.max
local Height = {ox=0,oz=0}

-- Cache the barycentric transform once, using the same top faces as the visible pavement.
function Height:tri(x,y,z,u,v,w,p,q,r)
    local ax,az,bx,bz = u-x,w-z,p-x,r-z
    local det = ax*bz-az*bx
    if math.abs(det)<1e-8 then return end
    local face = {x,z,y,bz/det,-bx/det,-az/det,ax/det,v-y,q-y}
    patches:add(face,min(x,u,p),min(z,w,r),max(x,u,p),max(z,w,r))
end

-- Store the same rotated footprints as the renderer, independent of tile streaming.
function Height.deck(p,length,width,y)
    local x,z = p.x,p.z
    local c,s = p.c or 1,p.s or 0
    local u,v = length*c/2,-length*s/2
    local a,b = width*s/2,width*c/2
    Height:tri(x-u-a,y,z-v-b,x-u+a,y,z-v+b,x+u+a,y,z+v+b)
    Height:tri(x-u-a,y,z-v-b,x+u+a,y,z+v+b,x+u-a,y,z+v-b)
end

function Height.corner(x,z)
    local y = Surface.bend
    for i=1,16 do
        local a,b = (i-1)*math.pi/8,i*math.pi/8
        Height:tri(x,y,z,x+3.5*math.cos(a),y,z+3.5*math.sin(a),x+3.5*math.cos(b),y,z+3.5*math.sin(b))
    end
end

function Height.lift(x,z)
    local faces = patches:at(x,z)
    if not faces then return 0 end
    local h = 0
    for i=1,#faces do
        local f = faces[i]
        local dx,dz = x-f[1],z-f[2]
        local u = dx*f[4]+dz*f[5]
        if u>=-1e-7 and u<=1.0000001 then
            local v = dx*f[6]+dz*f[7]
            if v>=-1e-7 and u+v<=1.0000001 then h=max(h,f[3]+u*f[8]+v*f[9]) end
        end
    end
    return h
end

return Height
