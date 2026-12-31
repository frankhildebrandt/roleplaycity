local M = require("games.linden.scenery.materials")
local Fabric = {}
Fabric.__index = Fabric

-- Sew matte cloth from points of the form {x,y,z,shade}. A shade below one darkens the hollow of a fold.
-- Without a material of its own the cloth stays plain.
function Fabric.new(k,color,material)
    return setmetatable({k=k,color=color,material=material or M.wear,start=k.g.smooth and k.g:triangles()},Fabric)
end

local function dyed(material,color,shade)
    local r,g,b = math.floor(color/65536),math.floor(color/256)%256,color%256
    local function tone(v) return math.floor(v*(shade or 1)+0.5) end
    return material+tone(r)*65536+tone(g)*256+tone(b)
end

function Fabric:tri(a,b,c)
    local g,material,color = self.k.g,self.material,self.color
    local paint = material+color
    if g.vertexColors then
        paint = g:vertexColors(dyed(material,color,a[4]),dyed(material,color,b[4]),dyed(material,color,c[4]))
    end
    self.k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3],paint)
end

function Fabric:quad(a,b,c,d)
    self:tri(a,b,c)
    self:tri(a,c,d)
end

-- Span rows of equal length from top to bottom. The front of the cloth faces +Z while each row runs towards +X.
function Fabric:sheet(rows)
    for j = 2,#rows do
        local above,below = rows[j-1],rows[j]
        for i = 2,#above do self:quad(above[i-1],below[i-1],below[i],above[i]) end
    end
end

-- Close a row above it, or below it when the turn is reversed.
function Fabric:cap(pole,row,reversed)
    for i = 2,#row do
        local a,b = row[i-1],row[i]
        if reversed then a,b = b,a end
        self:tri(pole,a,b)
    end
end

-- Round every bend up to this angle and keep cut edges crisp.
function Fabric:finish(degrees)
    if self.start then self.k.g:smooth(degrees or 48,self.start) end
end

-- The point between two others, including its shade.
function Fabric.between(a,b,t)
    return {a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t,a[3]+(b[3]-a[3])*t,(a[4] or 1)+((b[4] or 1)-(a[4] or 1))*t}
end

-- The same point in front of the cloth.
function Fabric.raised(p,z)
    return {p[1],p[2],p[3]+z,p[4]}
end

return Fabric
