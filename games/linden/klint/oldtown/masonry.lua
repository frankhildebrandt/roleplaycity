local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Masonry = {}
local iron,stone = M.iron+0x293133,M.exterior(M.concrete)+0xa99a83
local brick,plaster = M.exterior(M.brick),M.exterior(M.plaster)
local cladding = {
    quay = {M.salt+0x794634,brick+0x783c2d,M.salt+0x574639,brick+0x93603d,
            M.exterior(M.planks)+0x585852,plaster+0x9a8b73},
    loft = {brick+0x603c35,brick+0x95583a,brick+0x7b4b42,plaster+0x827567},
    tenement = {brick+0x66392e,brick+0x8e5839,plaster+0x817c70},
    luxury = {brick+0x745143,plaster+0xaca08d,plaster+0xb8a38b},
    estate = {brick+0x65443c,plaster+0x847e73,M.exterior(M.concrete)+0x857a69},
}
local profiles = {
    {trim=stone, pier=brick+0x744132, base=M.salt+0x594638, frame=iron, width=0.56, height=1.79, pitch=3},
    {trim=M.concrete+0xb5a284, pier=brick+0x844733, base=brick+0x59362b, frame=iron, width=0.79, height=2.19, pitch=4},
    {trim=M.iron+0x485752, pier=M.iron+0x364442, base=M.iron+0x38413f, frame=iron, width=0.78, height=2, pitch=3.7},
    {trim=M.concrete+0x877761, pier=brick+0x6a483d, base=M.salt+0x694134, frame=M.iron+0x3e3933, width=0.66, height=1.98, pitch=3.4},
    {trim=M.iron+0x3e4849, pier=M.iron+0x4f5651, base=brick+0x4d392f, frame=M.iron+0x958974, width=0.64, height=1.77, pitch=3.1},
    {trim=M.concrete+0xb3a58e, pier=M.exterior(M.concrete)+0xada08a, base=M.iron+0x393e3d, frame=iron, width=0.71, height=2.14, pitch=3.6},
}

function Masonry.finish(b)
    local palette = cladding[b.style]
    local industrial = b.style=="quay" or b.style=="loft"
    local profile = industrial and b.seed%6+1 or (b.style=="luxury" and 6 or b.seed%2*3+1)
    return palette[b.seed%#palette+1],profiles[profile]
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

-- A continuous ledge casts a shadow below an entire row without hidden end faces.
function Masonry.ledge(k,x,y,z,w,h,depth,color)
    local a,b = x-w/2,x+w/2
    Paint.face(k,x,y,z+depth,w,h,color)
    if k.detail>0 then return end
    for s=-1,1,2 do
        local v = y+s*h/2
        local u,t = z+depth*(1+s)/2,z+depth*(1-s)/2
        k:tri(a,v,u,b,v,u,b,v,t,color)
        k:tri(a,v,u,b,v,t,a,v,t,color)
    end
end

return Masonry
