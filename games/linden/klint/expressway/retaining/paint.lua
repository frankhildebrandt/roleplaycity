local M = require("games.linden.scenery.materials")
local Paint = M.palette(M.concrete,{
    wall=0x66655e, grit=0x47483f, wet=0x3e433e, lime=0x898371, seam=0x2d302a,
})

-- Measuring meshes and older clients accept a single packed colour.
function Paint.tint(k,plain,a,b,c)
    if k.g.vertexColors then return k.g:vertexColors(a,b,c) end
    return plain
end

return Paint
