local Buckets = require("engine.world.buckets")
local min,max = math.min,math.max
local Height = {ox=0,oz=0,patches=Buckets.new(4)}

-- A separate mesh can share the lookup without raising the street collision surface.
function Height.new()
    return setmetatable({patches=Buckets.new(4)}, {__index=Height})
end

-- Cache the barycentric transform once, using the same top faces as the visible pavement.
function Height:tri(x,y,z,u,v,w,p,q,r,color)
    local ax,az,bx,bz = u-x,w-z,p-x,r-z
    local det = ax*bz-az*bx
    if math.abs(det)<1e-8 then return end
    local material = color and color-color%0x1000000
    local face = {x,z,y,bz/det,-bx/det,-az/det,ax/det,v-y,q-y,material}
    self.patches:add(face,min(x,u,p),min(z,w,r),max(x,u,p),max(z,w,r))
end

-- Store the same rotated footprints as the renderer, independent of tile streaming.
function Height.deck(p,length,width,y,color)
    local x,z = p.x,p.z
    local c,s = p.c or 1,p.s or 0
    local u,v = length*c/2,-length*s/2
    local a,b = width*s/2,width*c/2
    Height:tri(x-u-a,y,z-v-b,x-u+a,y,z-v+b,x+u+a,y,z+v+b,color)
    Height:tri(x-u-a,y,z-v-b,x+u+a,y,z+v+b,x+u-a,y,z+v-b,color)
end

function Height:surface(x,z)
    local faces = self.patches:at(x,z)
    if not faces then return 0 end
    local h,material = 0,nil
    for i=1,#faces do
        local f = faces[i]
        local dx,dz = x-f[1],z-f[2]
        local u = dx*f[4]+dz*f[5]
        if u>=-1e-7 and u<=1.0000001 then
            local v = dx*f[6]+dz*f[7]
            if v>=-1e-7 and u+v<=1.0000001 then
                local y = f[3]+u*f[8]+v*f[9]
                if y>h then h,material = y,f[10] end
            end
        end
    end
    return h,material
end

function Height.lift(x,z)
    return (Height:surface(x,z))
end

return Height
