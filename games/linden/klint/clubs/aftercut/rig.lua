local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Rig = {stacks={-7.3,-12.7}}
local steel,black = M.iron+0x666878,M.iron+0x191922
local paint,mesh,cone = M.wear+0x1e1d29,M.iron+0x32323e,M.wear+0x363545
local scuff,mirror = 0x6b6a74,M.lacquer+0xc4cad6
-- Metres from the middle of the dance floor to the two halves of the mirror ball.
local ball = {y=2.86,r=0.33,shift=0.17}
local heads = {-4.6,-2.1,2.1,4.35}
local hazer = {x=6.45,z=-14.6}

function Rig.solids(solid)
    for _,z in ipairs(Rig.stacks) do solid(4.2,z,0.82,0.92,2.36,0.01) end
    solid(hazer.x,hazer.z,0.62,0.46,0.5,0.01)
end

-- The driver sits behind a pressed grille, with bare metal showing at the lifting corners.
local function bass(k,y)
    k:bevel(0,y,0,0.92,0.9,0.78,paint,0.032,0.024,true)
    local n = k.detail==0 and 24 or 12
    k:tube(0,y,0.389,0,y,0.409,0.366,0.354,n,black)
    k:rod(0,y,0.407,0,y,0.414,0.318,cone,n)
    k:oval(0,y,0.415,0.124,0.124,0.036,n/2,black)
    if k.detail>0 then return end
    k:loop(0,y,0.421,0.314,0.314,0.026,M.wear+0x211f2a,true,n)
    for _,r in ipairs({0.25,0.19}) do k:loop(0,y,0.421,r,r,0.006,black,true,n) end
    for i=-5,5 do k:rod(i*0.064,y-math.sqrt(0.352^2-(i*0.064)^2),0.432,i*0.064,y+math.sqrt(0.352^2-(i*0.064)^2),0.432,0.0035,mesh,3) end
    for s=-1,1,2 do
        for t=-1,1,2 do
            k:bevel(s*0.414,y+t*0.401,0.384,0.084,0.088,0.04,steel,0.011)
            k:rod(s*0.414,y+t*0.401,0.404,s*0.414,y+t*0.401,0.409,0.011,black,6)
        end
        k:box(s*0.46,y,0,0.014,0.11,0.24,0x090914)
        k:rod(s*0.469,y,-0.11,s*0.469,y,0.11,0.018,steel,8)
    end
end

-- The horn of the top cabinet narrows from its square mouth to the throat.
local function horn(k,glow)
    local y,z = 2.085,0.35
    k:bevel(0,y,0,0.87,0.56,0.68,paint,0.033,0.024,true)
    k:box(0,y,z+0.001,0.8,0.46,0.006,black)
    local w,h,u,v,back = 0.27,0.2,0.07,0.06,z+0.006
    for s=-1,1,2 do
        k:tri(0.1+s*w,y-s*h,z+0.05,0.1+s*w,y+s*h,z+0.05,0.1+s*u,y+s*v,back,cone)
        k:tri(0.1+s*w,y-s*h,z+0.05,0.1+s*u,y+s*v,back,0.1+s*u,y-s*v,back,cone)
        k:tri(0.1+s*w,y+s*h,z+0.05,0.1-s*w,y+s*h,z+0.05,0.1-s*u,y+s*v,back,mesh)
        k:tri(0.1+s*w,y+s*h,z+0.05,0.1-s*u,y+s*v,back,0.1+s*u,y+s*v,back,mesh)
        k:box(0.1+s*w,y,z+0.027,0.018,2*h+0.018,0.054,black)
        k:box(0.1,y+s*h,z+0.027,2*w,0.018,0.054,black)
    end
    k:rod(-0.295,y+0.09,z+0.004,-0.295,y+0.09,z+0.02,0.088,cone,k.detail==0 and 18 or 8)
    k:rod(-0.295,y-0.12,z+0.004,-0.295,y-0.12,z+0.02,0.064,cone,k.detail==0 and 18 or 8)
    k:box(-0.3,y-0.215,z+0.012,0.07,0.014,0.012,glow)
    if k.detail>0 then return end
    k:post(0.1,y-0.055,z+0.012,0.018,0.11,steel,nil,8)
    for s=-1,1,2 do k:bevel(s*0.395,y-0.235,z,0.07,0.075,0.03,steel,0.009) end
    k:box(0,2.372,-0.1,0.2,0.014,0.3,steel)
    k:cord(0.012,0x15151c,{-0.24,2.18,-0.345, -0.28,1.9,-0.44, -0.2,1.4,-0.42, -0.26,0.7,-0.45, -0.2,0.02,-0.5})
end

-- Two bass cabinets and a horn on worn corners. Years of loading have scraped the edges grey.
function Rig.stack(k,glow)
    for i=0,1 do bass(k,0.45+i*0.9) end
    horn(k,glow)
    if k.detail>0 then return end
    for i,p in ipairs({{-0.31,0.05,0.2,3},{0.19,0.885,0.27,-1},{-0.12,1.775,0.16,2},{0.36,0.93,0.07,80},{-0.43,1.2,0.16,88}}) do
        Paint.face(k,p[1],p[2],0.394,p[3],0.005+i%3*0.003,scuff,p[4])
    end
end

-- One moving light under the middle beam. The lens looks down at the record.
local function head(k,x,lamp)
    k:bevel(x,3.37,-10,0.3,0.15,0.3,black,0.03,0.02)
    local f = k:at(x,3.12,-10,x<0 and 90 or -90)
    for s=-1,1,2 do f:box(s*0.155,0.05,0,0.03,0.3,0.11,black) end
    local dy,dz = -0.17,0.12
    f:tube(0,-dy*0.7,-dz*0.7,0,dy*0.7,dz*0.7,0.1,0.125,14,black)
    f:rod(0,dy*0.7,dz*0.7,0,dy*0.78,dz*0.78,0.105,lamp,14)
    f:rod(0,dy*0.6,dz*0.6,0,dy*0.68,dz*0.68,0.133,steel,14)
end

-- Facets follow one half of a ball. Both halves slide apart along the cut like the record below.
local function half(k,s)
    local rows,sides = 10,12
    local y = ball.y+s*ball.shift/2
    local x = s*0.045
    local function at(i,j)
        local a,b = math.pi*i/rows,math.pi*j/sides
        return x+s*ball.r*math.sin(a)*math.sin(b),y+ball.r*math.cos(a),ball.r*math.sin(a)*math.cos(b)*s
    end
    for i=0,rows-1 do
        for j=0,sides-1 do
            local a,b,c = at(i,j)
            local d,e,f = at(i+1,j)
            local u,v,w = at(i+1,j+1)
            local p,q,r = at(i,j+1)
            local tint = mirror-(i*5+j*3)%4*0x101010
            if i<rows-1 then k:tri(a,b,c,d,e,f,u,v,w,tint) end
            if i>0 then k:tri(a,b,c,u,v,w,p,q,r,tint) end
        end
    end
    for i=0,rows-1 do
        local _,b,c = at(i,0)
        local _,e,f = at(i+1,0)
        local _,v,w = at(i+1,sides)
        local _,q,r = at(i,sides)
        if i<rows-1 then k:tri(x,b,c,x,v,w,x,e,f,black) end
        if i>0 then k:tri(x,b,c,x,q,r,x,v,w,black) end
    end
    k:post(x+s*0.05,y+ball.r*0.96,0,0.008,3.45-y-ball.r*0.96,steel)
end

-- The machine stands by the service wall. A hose leads the fog down to the floor.
local function fog(k)
    local f = k:at(hazer.x,0,hazer.z,-90)
    f:bevel(0,0.16,0,0.4,0.27,0.56,black,0.024,0.014)
    for i=-3,3 do f:box(i*0.046,0.303,-0.06,0.022,0.01,0.3,steel) end
    f:tube(0,0.16,0.28,0,0.13,0.36,0.05,0.065,12,steel)
    f:cord(0.05,M.wear+0x24242b,{0,0.12,0.35, 0.02,0.07,0.5, 0.15,0.06,0.72})
    f:rod(0.12,0.24,0.285,0.12,0.24,0.29,0.012,0x0137d98a,8)
    f:bevel(-0.16,0.42,-0.1,0.14,0.22,0.2,M.wear+0xb9c1bd,0.03,0.02)
    f:post(-0.16,0.53,-0.1,0.025,0.04,0x2c5dbd,nil,8)
end

function Rig.draw(k,glow,violet)
    for _,z in ipairs(Rig.stacks) do Rig.stack(k:at(4.2,0.01,z,-90),glow) end
    if k.detail>0 then return end
    for i,x in ipairs(heads) do head(k,x,i%2==0 and glow or violet) end
    local f = k:at(0,0,-10,-5)
    for s=-1,1,2 do half(f,s) end
    fog(k)
end

return Rig
