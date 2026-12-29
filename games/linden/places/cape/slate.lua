local M = require("games.linden.scenery.materials")
local colors = M.palette(M.rock, {0x536275,0x414d5e,0x626e80,0x45596b,0x6c747c,0x4c5561})
local Slate = {}
local piles = {{-11.18,-2.36,3.54,3.15}, {10.22,-1.81,4.14,3.16}, {11.6,4.28,2.44,1.27}}

local function face(i)
    return -6.68+0.205*i*i+0.38*math.sin(11*i)
end

local function fault(i, t)
    return 4.18*(i-0.5) + t*(1.64*math.sin(i*17)+0.87*math.sin(i*5+t*9))
end

function Slate.install(site)
    for i = -3, 3 do
        site:box(i*4.18,5.25,face(i)-3.409, 4.18,10.94,6.81)
    end
    for _, pile in ipairs(piles) do
        local x, z, r, h = unpack(pile)
        site:box(x,h/2,z, 1.65*r,h,0.872*r)
        site:box(x,0.283*h,z, 0.94*r,0.57*h,1.589*r)
    end
end

-- Stagger the strata on both sides of each vertical fault. The top course meets the cut hillside.
local function ledge(k, i, j, count)
    local z = face(i)
    local a, b = (j-1)/count, j/count
    local h = 12.21+1.037*math.sin(3.64*i)-0.32*i*i
    local left, right = fault(i,a)-0.31, fault(i+1,a)+0.31
    local u, v = fault(i,b)-0.33, fault(i+1,b)+0.33
    local seed = 41*i+17*j
    local y = h*a-0.88
    local top = h*b+0.37*math.sin(seed)
    local edge = top+0.47*math.cos(seed*0.71)
    local near = z-4.9*a+(0.19+0.677*a)*math.sin(seed*3)
    local p, q = near-0.48-0.392*math.cos(seed), near-0.22+0.524*math.sin(seed)
    local color = colors[1+math.floor(53*math.sin(seed))%#colors]
    k:tri(left,y,near, right,y,near, v,edge,q,color)
    k:tri(left,y,near, v,edge,q, u,top,p,color)
    k:tri(u,top,p, v,edge,q, v,edge,-13.6,colors[3])
    k:tri(u,top,p, v,edge,-13.6, u,top,-13.6,colors[3])
    if k.detail < 3 then
        k:tri(left,y,near, u,top,p, u,top,-13.6,color)
        k:tri(left,y,near, u,top,-13.6, left,y,-13.6,color)
        k:tri(right,y,near, v,edge,-13.6, v,edge,q,color)
        k:tri(right,y,near, right,y,-13.6, v,edge,-13.6,color)
    end
    if k.detail == 0 and seed%3 ~= 0 then
        k:tri(u,top-0.124,p+0.124, v,edge-0.058,q+0.073, u,top,p+0.045,0x818994)
        k:tri(left+0.29,y,near+0.063, left+0.489,y,near+0.062,
              u+(v-u)*0.46,0.54*top+0.46*edge,0.54*p+0.46*q+0.044,0x343d4b)
    end
end

local function rubble(k, x, z, r, h)
    local n = ({12,9,7,5})[k.detail+1]
    local u, v = x+r, z
    for i = 1, n do
        local a = 2*math.pi*i/n
        local reach = r*(1-0.16*math.sin(a*3.5)^2)
        local p, q = x+math.cos(a)*reach, z+math.sin(a)*reach*0.85
        k:tri(u,-0.23,v, x-r*0.14,h,z, p,-0.23,q,colors[1+i%6])
        u, v = p, q
    end
    if k.detail >= 2 then return end
    for j = 1, k.detail == 0 and 39 or 10 do
        local t, a = math.sqrt((j*0.4182)%1), j*2.39+x
        local dx, dz = x+r*(t*math.cos(a)-0.14*(1-t)), z+0.85*r*t*math.sin(a)
        local w = 0.41+0.835*(j*0.235%1)
        k:box(dx,h*(1-t)-0.081,dz, w,0.176+j%3*0.087,w*0.769,colors[1+j%6],-0.69*math.cos(a),0.58*math.sin(a))
    end
end

function Slate.draw(k)
    local n = ({8,5,3,1})[k.detail+1]
    for i = -3, 3 do
        for j = 1, n do ledge(k,i,j,n) end
    end
    for _, pile in ipairs(piles) do rubble(k,unpack(pile)) end
end

return Slate
