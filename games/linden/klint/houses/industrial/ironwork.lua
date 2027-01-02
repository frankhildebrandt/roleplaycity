-- The cast-iron front of a loft: slender half columns between the windows, a cornice on every floor and a deep one
-- on top. Further away only the thicker columns remain, which divide the front into bays.
local Surface = require("games.linden.klint.houses.industrial.surface")
local Ironwork = {}

-- Three faces of a shaft in front of the pier. Further away two of them meet in an edge.
local function shaft(k,s,x,z,half,low,high,color)
    local out,flat = z+s*half*1.2,k.detail==0 and half/2 or 0
    local shade = Surface.shade(color,0.86)
    if flat>0 then k:panel(x,(low+high)/2,out,half,high-low,color) end
    for way=-1,1,2 do
        local a,b = x+way*flat,x+way*half
        local left,right,near,far = a,b,out,z
        if way*s<0 then left,right,near,far = b,a,z,out end
        k:tri(left,low,near,right,low,far,right,high,far,shade)
        k:tri(left,low,near,right,high,far,left,high,near,shade)
    end
end

-- The capital shows its face and its underside to the street.
local function capital(k,s,x,z,top,color)
    local out = z+s*0.27
    k:panel(x,top-0.11,out,0.44,0.22,color)
    Surface.soffit(k,x-0.22,top-0.22,x+0.22,top-0.22,z,out,Surface.shade(color,0.6))
end

-- A cornice is a fascia, the shelf below it and the ledge above it.
local function cornice(wall,y,height,reach,color)
    local k,z,out,left,right = wall.k,wall.out,wall.out+wall.s*reach,wall.left-0.02,wall.right+0.02
    k:panel((left+right)/2,y,out,right-left,height,color)
    if k.detail>1 then return end
    Surface.soffit(k,left,y-height/2,right,y-height/2,z,out,Surface.shade(color,0.7))
    Surface.ledge(k,left,right,y+height/2,z,out,color)
    Surface.flank(k,left,-1,z,out,y-height/2,y+height/2,color)
    Surface.flank(k,right,1,z,out,y-height/2,y+height/2,color)
end

function Ironwork.draw(wall)
    local k,bays,color = wall.k,wall.bays,wall.look.pier
    for floor=1,bays.floors do
        local y = wall:line(floor-0.5)
        local foot,head = y-bays.height/2,y+bays.height/2
        for i=0,bays.count do
            local x = (i-bays.count/2)*bays.gap
            if i==0 then x = x+0.24 elseif i==bays.count then x = x-0.24 end
            if k.detail==0 or k.detail==1 and i%2==0 then shaft(k,wall.s,x,wall.out,i%2==0 and 0.19 or 0.14,foot,head,color) end
            if k.detail==0 and i%2==0 then capital(k,wall.s,x,wall.out,head,color) end
        end
        if floor<bays.floors then cornice(wall,head+0.42,0.2,0.24,color) end
    end
    cornice(wall,wall.top+0.1,0.5,0.55,color)
    if k.detail>0 then return end
    for i=0,bays.count do
        local x = (i/bays.count-0.5)*(2*wall.half-0.5)
        k:box(x,wall.top-0.3,wall.out+wall.s*0.2,0.14,0.34,0.4,color)
    end
end

return Ironwork
