local function point(ring,angle)
    return (ring[4] or 0)+ring[2]*math.cos(angle),ring[1],(ring[5] or 0)+ring[3]*math.sin(angle)
end

local function facet(k,low,high,a,b,color)
    local x,y,z = point(low,b)
    local u,v,w = point(high,a)
    local p,q,r = point(low,a)
    k:tri(x,y,z,p,q,r,u,v,w,color)
    p,q,r = point(high,b)
    k:tri(x,y,z,u,v,w,p,q,r,color)
end

-- A soft skin over elliptic rings. Each ring gives height, half width, half depth and optionally its centre in X and Z.
-- Angles in radians limit the skin to a part of the round, a quarter turn is the front.
return function(k,rings,color,sides,from,to)
    local start = k.g.smooth and k.g:triangles()
    sides,from = sides or 12,from or 0
    local step = ((to or from+2*math.pi)-from)/sides
    for j=1,#rings-1 do
        for n=1,sides do facet(k,rings[j],rings[j+1],from+(n-1)*step,from+n*step,color) end
    end
    if start then k.g:smooth(50,start) end
end
