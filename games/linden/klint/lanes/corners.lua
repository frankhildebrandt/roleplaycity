local function key(p)
    return ("%.4f:%.4f"):format(p.x,p.z)
end

-- Walk back from a clipped end to the first full-height stone on the same side.
local function arm(chain,p,field)
    local result = {}
    while p and #result<24 do
        result[#result+1] = p
        local v = p[field]
        if v.h==1 then return v,result end
        if v.h==0 then return end
        p = chain[key(v)]
    end
end

-- Fit a curve into the pavement. Facing ramps and isolated driveways remain at road level.
local function join(a,b,start,finish,emit)
    local u,left = arm(finish,a,"a")
    local v,right = arm(start,b,"b")
    if not u or not v then return end
    local cross = u.nx*v.nz-u.nz*v.nx
    if cross<0.44 then return end
    local x,z = (a.b.x+b.a.x)/2,(a.b.z+b.a.z)/2
    if (u.x-x)^2+(u.z-z)^2>2.8^2 or (v.x-x)^2+(v.z-z)^2>2.8^2 then return end
    local last = u
    for i=1,8 do
        local t = i/8
        local s = 1-t
        local px,pz = u.x*s*s+2*s*t*x+v.x*t*t,u.z*s*s+2*s*t*z+v.z*t*t
        local nx = ((u.x+1.5*u.nx)*s+(v.x+1.5*v.nx)*t-px)/1.5
        local nz = ((u.z+1.5*u.nz)*s+(v.z+1.5*v.nz)*t-pz)/1.5
        local p = {x=px,z=pz,nx=nx,nz=nz,h=1}
        emit(last,p,{x=x,z=z})
        last=p
    end
    for _,p in ipairs(left) do p.skip=true end
    for _,p in ipairs(right) do p.skip=true end
end

-- Different named streets can form one continuous outside turn, including at a bridge landing.
-- A kerb that is dropped for a drive stays low around the turn.
local function bend(a,b,emit)
    local cross,dot = a.nx*b.nz-a.nz*b.nx,a.nx*b.nx+a.nz*b.nz
    local stop = a.quay and b.quay and dot < -0.999
    if cross>=-0.01 and not stop then return end
    local arc = stop and -math.pi or math.atan2(cross,dot)
    local x,z = a.x-3.5*a.nx,a.z-3.5*a.nz
    local steps,last = math.ceil(-arc/0.18),a
    for i=1,steps do
        local c,s = math.cos(arc*i/steps),math.sin(arc*i/steps)
        local nx,nz = c*a.nx-s*a.nz,s*a.nx+c*a.nz
        local p = {x=x+3.5*nx,z=z+3.5*nz,nx=nx,nz=nz,h=a.h+(b.h-a.h)*i/steps}
        emit(last,p)
        last=p
    end
end

return function(edges,emit)
    local start,finish,ends = {},{},{}
    for _,p in ipairs(edges) do
        start[key(p.a)],finish[key(p.b)] = p,p
        if p.a.h==0 then ends[#ends+1]=p end
    end
    for _,p in ipairs(edges) do
        if p.b.h==0 then
            for _,q in ipairs(ends) do
                if not q.skip and (q.a.x-p.b.x)^2+(q.a.z-p.b.z)^2 < 0.62^2 then
                    join(p,q,start,finish,emit)
                    if p.skip then break end
                end
            end
        end
    end
    local turns = {}
    local function origin(p)
        return ("%.3f:%.3f"):format(p.x-3.5*p.nx,p.z-3.5*p.nz)
    end
    for _,p in ipairs(edges) do
        if not p.skip and p.a.h>0 and not finish[key(p.a)] then turns[origin(p.a)]=p.a end
    end
    for _,p in ipairs(edges) do
        if not p.skip then
            local q = p.b.h>0 and not start[key(p.b)] and turns[origin(p.b)]
            if q then bend(p.b,q,emit) end
            emit(p.a,p.b)
        end
    end
end
