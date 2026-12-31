local Slab = {}

-- Every stair that arrives on this storey needs its well. The offset moves the house into the frame of the caller.
local function wells(b,level,offset)
    local list = {}
    for i,f in ipairs(b.arrivals[level]) do
        local back = f.z-f.side*f.length
        list[i] = {x1=f.x-f.half,x2=f.x+f.half,z1=math.min(f.z,back)+offset,z2=math.max(f.z,back)+offset}
    end
    return list
end

local function cut(list,x1,x2,z1,z2,holes,index)
    if x2-x1<0.01 or z2-z1<0.01 then return end
    local h = holes[index]
    if not h then
        list[#list+1] = {x1,x2,z1,z2}
    elseif h.x1>=x2 or h.x2<=x1 or h.z1>=z2 or h.z2<=z1 then
        cut(list,x1,x2,z1,z2,holes,index+1)
    else
        cut(list,x1,x2,z1,math.max(z1,h.z1),holes,index+1)
        cut(list,x1,x2,math.min(z2,h.z2),z2,holes,index+1)
        local low,high = math.max(z1,h.z1),math.min(z2,h.z2)
        cut(list,x1,math.max(x1,h.x1),low,high,holes,index+1)
        cut(list,math.min(x2,h.x2),x2,low,high,holes,index+1)
    end
end

-- A floor plate or cornice over the whole house that leaves the stairs open.
function Slab.draw(k,b,level,x,y,z,w,h,d,color,offset)
    local pieces = {}
    cut(pieces,x-w/2,x+w/2,z-d/2,z+d/2,wells(b,level,offset or 0),1)
    for _,p in ipairs(pieces) do
        k:box((p[1]+p[2])/2,y,(p[3]+p[4])/2,p[2]-p[1],h,p[4]-p[3],color)
    end
end

return Slab
