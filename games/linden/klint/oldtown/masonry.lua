local Paint = require("games.linden.scenery.traces.paint")
local Masonry = {}

function Masonry.bay(b)
    return (b.seed%2==0 and 1 or -1)*b.w*0.17,math.min(4.4,b.w*0.4)
end

-- Only the outward face and the two reveals can be seen between the sill and cornice.
function Masonry.pier(k,x,y,z,w,h,depth,color)
    local a,b = y-h/2,y+h/2
    Paint.face(k,x,y,z+depth,w,h,color)
    for s=-1,1,2 do
        local u = x+s*w/2
        local v,t = z+depth*(1+s)/2,z+depth*(1-s)/2
        k:tri(u,a,v,u,a,t,u,b,t,color)
        k:tri(u,a,v,u,b,t,u,b,v,color)
    end
end

-- Place and width of a pier at the end of an elevation. It reaches as far past the wall as the pier around the corner
-- stands out, so no notch is left between the two.
function Masonry.corner(span,w,depth)
    return (span-w+depth)/2, w+depth
end

-- A continuous ledge casts a shadow below an entire row without hidden end faces. Only somebody close by sees its top.
function Masonry.ledge(k,x,y,z,w,h,depth,color)
    local a,b = x-w/2,x+w/2
    Paint.face(k,x,y,z+depth,w,h,color)
    for s=-1,k.detail==0 and 1 or -1,2 do
        local v = y+s*h/2
        local u,t = z+depth*(1+s)/2,z+depth*(1-s)/2
        k:tri(a,v,u,b,v,u,b,v,t,color)
        k:tri(a,v,u,b,v,t,a,v,t,color)
    end
end

return Masonry
