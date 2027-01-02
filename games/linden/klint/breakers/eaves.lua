-- Undersides and edges of projecting slabs, and the low hipped roofs.
local Eaves = {}

-- One lining below an overhang, facing down.
function Eaves.soffit(k,x1,x2,z1,z2,y,color)
    if k.detail>1 then return end
    k:tri(x1,y,z1, x2,y,z1, x2,y,z2, color)
    k:tri(x1,y,z1, x2,y,z2, x1,y,z2, color)
end

-- Rain leaves the slab at a folded metal strip instead of running back along its underside.
function Eaves.drip(k,y,z,w,metal)
    if k.detail>1 then return end
    k:box(0,y,z+0.012,w-0.02,0.045,0.036,metal)
end

-- A downpipe with its rainwater head below a slab.
function Eaves.pipe(k,x,z,low,high,metal)
    k:box(x,(low+high)/2,z,0.085,high-low,0.085,metal)
    k:box(x,high-0.16,z,0.24,0.22,0.15,metal)
end

-- Four slopes meet in a ridge along the longer side. The roof plate closes them from below.
function Eaves.hip(k,x,y,z,w,d,rise,color)
    local u,v = w/2,d/2
    local r,t = math.max(0,u-v)*0.9+0.2,math.max(0,v-u)*0.9+0.2
    for s=-1,1,2 do
        local function at(a,b) return x+s*a,z+s*b end
        local ax,az = at(-u,v)
        local bx,bz = at(u,v)
        local cx,cz = at(r,t)
        local dx,dz = at(-r,t)
        local ex,ez = at(u,-v)
        local fx,fz = at(r,-t)
        k:tri(ax,y,az, bx,y,bz, cx,y+rise,cz, color)
        k:tri(ax,y,az, cx,y+rise,cz, dx,y+rise,dz, color)
        k:tri(bx,y,bz, ex,y,ez, fx,y+rise,fz, color)
        k:tri(bx,y,bz, fx,y+rise,fz, cx,y+rise,cz, color)
        if s==1 then
            local gx,gz = at(-r,-t)
            k:tri(cx,y+rise,cz, fx,y+rise,fz, gx,y+rise,gz, color)
            k:tri(cx,y+rise,cz, gx,y+rise,gz, dx,y+rise,dz, color)
        end
    end
end

return Eaves
