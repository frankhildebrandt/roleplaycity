local Cloth = {}

-- Fabric has two visible faces, even when the camera is under the canopy.
function Cloth.triangle(k, x,y,z, u,v,w, a,b,c, color)
    k:tri(x,y,z, u,v,w, a,b,c,color)
    k:tri(x,y,z, a,b,c, u,v,w,color)
end

function Cloth.pennant(k, x, y, z, width, height, color)
    k:flag(x, z, function()
        Cloth.triangle(k, x,y,z, x+width,y-height*0.35,z+0.12, x,y-height,z,color)
    end)
end

return Cloth
