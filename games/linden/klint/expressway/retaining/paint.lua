local M = require("games.linden.scenery.materials")
local Paint = M.palette(M.concrete,{
    wall=0x66655e, grit=0x47483f, wet=0x3e433e, lime=0x898371, seam=0x2d302a,
    chalk=0xaaa595, rust=0x6d4632,
    pours={0x7a776c,0x6a6962,0x86827a,0x72726b,0x7d7668,0x64665f,0x8b867a},
    buffs={0xa19f98,0x4d5051,0x8b8474,0xaca798,0x626c70},
    soffits={0xaba698,0x9b998e,0xb5b0a1,0xa39e90},
})

-- A repeatable number between zero and one for a fixed place in town. The last key tells several draws apart.
function Paint.chance(a,b,key)
    local n = (a*7919+b*10473+key*12997)%65521
    n = (n*n+a*31+key*7)%65521
    return (n*n+17)%65521/65521
end

function Paint.pick(list,chance)
    return list[1+math.floor(chance*#list)]
end

-- Measuring meshes and older clients accept a single packed colour.
function Paint.tint(k,plain,a,b,c)
    if k.g.vertexColors then return k.g:vertexColors(a,b,c) end
    return plain
end

function Paint.quad(k,l,b,r,t,d,color)
    k:tri(l,b,d, r,b,d, r,t,d,color)
    k:tri(l,b,d, r,t,d, l,t,d,color)
end

-- Water leaves its colour along the middle of a run and fades into the surface on both sides and below.
-- The edge above may slope, its height comes from a function of x.
function Paint.run(k,x,w,drift,edge,y,d,tone,color)
    k:tri(x-w,edge(x-w),d, x+drift,y,d, x,edge(x),d,Paint.tint(k,tone,tone,tone,color))
    k:tri(x,edge(x),d, x+drift,y,d, x+w*0.7,edge(x+w*0.7),d,Paint.tint(k,tone,color,tone,tone))
end

return Paint
