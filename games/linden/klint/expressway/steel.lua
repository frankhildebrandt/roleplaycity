local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local Steel = {}
local sqrt = math.sqrt

-- Each length of road was painted in another year. Plate carries the load, lattice fills the web.
local coats = {
    {plate=0x6a8569,lattice=0x7d987b},{plate=0x5f7a65,lattice=0x728d77},
    {plate=0x7d947a,lattice=0x8fa58b},{plate=0x718671,lattice=0x7a5b4b},
}
for _,coat in ipairs(coats) do M.palette(M.iron,coat) end
Steel.rust,Steel.primer,Steel.rivet = M.iron+0x6b3d28,M.iron+0x84543f,M.iron+0x8ba488
Steel.coat = coats[1]

-- A painting contract covers about a hundred metres.
function Steel.at(x,z)
    return Paint.pick(coats,Paint.chance(math.floor(x/96),math.floor(z/96),90))
end

function Steel.face(k,ax,ay,az,bx,by,bz,cx,cy,cz,dx,dy,dz,color)
    k:tri(ax,ay,az, bx,by,bz, cx,cy,cz,color)
    k:tri(ax,ay,az, cx,cy,cz, dx,dy,dz,color)
end

-- A square bar along local X whose two ends vanish inside the nodes.
function Steel.bar(k,x,y,z,u,v,r,color)
    local length = sqrt((u-x)^2+(v-y)^2)
    local a,b = -(v-y)/length*r,(u-x)/length*r
    local face = Steel.face
    face(k,x-a,y-b,z+r, u-a,v-b,z+r, u+a,v+b,z+r, x+a,y+b,z+r,color)
    face(k,u-a,v-b,z-r, x-a,y-b,z-r, x+a,y+b,z-r, u+a,v+b,z-r,color)
    face(k,x-a,y-b,z-r, u-a,v-b,z-r, u-a,v-b,z+r, x-a,y-b,z+r,color)
    face(k,x+a,y+b,z+r, u+a,v+b,z+r, u+a,v+b,z-r, x+a,y+b,z-r,color)
end

-- A plate that stands on another part, without the underside nobody sees.
function Steel.stand(k,x,y,z,w,h,d,color)
    local l,r,b,t,n,f = x-w/2,x+w/2,y-h/2,y+h/2,z-d/2,z+d/2
    local face = Steel.face
    face(k,l,b,f, r,b,f, r,t,f, l,t,f,color)
    face(k,r,b,n, l,b,n, l,t,n, r,t,n,color)
    face(k,r,b,f, r,b,n, r,t,n, r,t,f,color)
    face(k,l,b,n, l,b,f, l,t,f, l,t,n,color)
    face(k,l,t,f, r,t,f, r,t,n, l,t,n,color)
end

-- One small square that faces along Z, such as a rivet or a bolt head.
function Steel.stud(k,x,y,z,size,side,color)
    local w = size/2*side
    Steel.face(k,x-w,y-size/2,z, x+w,y-size/2,z, x+w,y+size/2,z, x-w,y+size/2,z,color)
end

return Steel
