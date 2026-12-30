local Buckets = require("engine.world.buckets")

-- Convex footprints wind clockwise in XZ. Keep each outside piece as soon as it
-- leaves the clip polygon. Only the remaining inside piece needs the next cut.
local function side(a,b,p)
    local d = (b.z-a.z)*(p.x-a.x)-(b.x-a.x)*(p.z-a.z)
    return math.abs(d)<1e-8 and 0 or d
end

local function split(poly,a,b)
    local inside,outside = {},{}
    local prev = poly[#poly]
    local u = side(a,b,prev)
    for _,p in ipairs(poly) do
        local v = side(a,b,p)
        if u*v<0 then
            local t = u/(u-v)
            local q = {x=prev.x+(p.x-prev.x)*t,z=prev.z+(p.z-prev.z)*t}
            inside[#inside+1],outside[#outside+1] = q,q
        end
        if v>=0 then inside[#inside+1]=p end
        if v<=0 then outside[#outside+1]=p end
        prev,u = p,v
    end
    return inside,outside
end

local function subtract(poly,mask,result)
    local start = #result
    local a = mask[#mask]
    for _,b in ipairs(mask) do
        local inside,outside = split(poly,a,b)
        if #inside<3 then
            -- A separating edge leaves the original polygon intact.
            for i=#result,start+1,-1 do result[i]=nil end
            return false
        end
        if #outside>=3 then result[#result+1]=outside end
        poly,a = inside,b
    end
    return true
end

-- Reserve the full footprint even when the visible part has several pieces.
return function(reach)
    local masks = Buckets.new(32)
    return function(poly,reserve)
        local left,right,top,bottom = math.huge,-math.huge,math.huge,-math.huge
        for _,p in ipairs(poly) do
            left,right = math.min(left,p.x),math.max(right,p.x)
            top,bottom = math.min(top,p.z),math.max(bottom,p.z)
        end
        poly.left,poly.right,poly.top,poly.bottom = left,right,top,bottom
        local pieces = {poly}
        if not reserve then
            -- An expanded lookup covers even a piece straddling a bucket boundary.
            assert(right-left<=2*reach and bottom-top<=2*reach)
            for _,mask in ipairs(masks:at((left+right)/2,(top+bottom)/2) or {}) do
                if left<mask.right and right>mask.left and top<mask.bottom and bottom>mask.top then
                    local result = {}
                    for _,piece in ipairs(pieces) do
                        if not subtract(piece,mask,result) then result[#result+1]=piece end
                    end
                    pieces=result
                    if #pieces==0 then return pieces end
                end
            end
        end
        masks:add(poly,left-reach,top-reach,right+reach,bottom+reach)
        return pieces
    end
end
