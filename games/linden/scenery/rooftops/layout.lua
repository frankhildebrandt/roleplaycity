-- Places for the pieces of one roof. Nothing overlaps, leaves the field or blocks what stands there already.
local Layout = {}
Layout.__index = Layout
local tries,margin = 28,0.35

-- A field has its middle at x and z. Blocked places come as rectangles with the same names.
function Layout.new(field,blocked,roll)
    local self = setmetatable({field=field,rects={},roll=roll},Layout)
    for i,r in ipairs(blocked or {}) do self.rects[i] = r end
    return self
end

local function free(self,x,z,w,d,gap)
    for _,r in ipairs(self.rects) do
        if math.abs(x-r.x)*2<w+r.w+2*gap and math.abs(z-r.z)*2<d+r.d+2*gap then return false end
    end
    return true
end

-- Pieces at the edge lean towards the next parapet, pieces near another one towards that one, all others stand anywhere.
local function worth(self,x,z,w,d,wish)
    local f = self.field
    if wish.near then return math.abs(x-wish.near.x)+math.abs(z-wish.near.z) end
    if not wish.edge then return 0 end
    return math.min(f.w/2-math.abs(x-f.x)-w/2,f.d/2-math.abs(z-f.z)-d/2)
end

-- The turn is free unless the wish names one. Without a fitting place the piece stays away.
function Layout:take(w,d,wish)
    wish = wish or {}
    local f,roll,best = self.field,self.roll,nil
    local gap = wish.gap or 0.6
    for try=1,tries do
        local quarter = wish.quarter or math.floor(roll()*4)
        local u,v = w,d
        if quarter%2==1 then u,v = d,w end
        local x,z = (f.w-u)/2-margin,(f.d-v)/2-margin
        local a,b = roll()*2-1,roll()*2-1
        if wish.edge then
            if try%2==0 then a = a<0 and -1 or 1 else b = b<0 and -1 or 1 end
        end
        x,z = x>=0 and f.x+a*x,z>=0 and f.z+b*z
        if x and z and free(self,x,z,u,v,gap) then
            local value = worth(self,x,z,u,v,wish)
            if not best or value<best.value then best = {x=x,z=z,w=u,d=v,quarter=quarter,value=value} end
            if not wish.near and not wish.edge then break end
        end
    end
    if best then self.rects[#self.rects+1] = best end
    return best
end

return Layout
