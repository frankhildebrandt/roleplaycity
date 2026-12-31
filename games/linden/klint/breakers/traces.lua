local Form = require("games.linden.klint.breakers.form")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local shingle = M.palette(M.rock,{0x8b908c,0xd5c8af,0x716b60,0xb7af9b})
local leaves = M.palette(M.leaves,{0x8d734d,0x777a4e,0xab905f,0x757054})
local bronze,zinc = M.iron+0x64776c,M.iron+0x90958e

-- Freshly washed edges have only a short damp patch. Salt follows one side of the older trails.
local function runoff(k,x,y,z,w,h,base,seed)
    local fresh = math.floor(seed/17)%4==0
    if fresh then w,h = w*0.77,h*0.48 end
    local wet = base-(fresh and 0x0d0c09 or 0x181712)
    local axis = x+w*(seed%9-4)*0.08
    local a,b = axis-w*0.37,axis+w*0.18
    local tip = a+w*(0.12+math.floor(seed/13)%5*0.054)
    local u,v = y-h*0.23,y-h*0.36
    k:tri(x-w,y,z, a,u,z, x+w,y,z,wet)
    k:tri(a,u,z, b,v,z, x+w,y,z,wet)
    k:tri(a,u,z, tip,y-h,z, b,v,z,wet)
    if fresh then return end
    local tone = base%0x1000000
    local lime = M.plaster+(tone<0x900000 and 0x8c9187 or tone<0xb00000 and 0xbdc1b6 or 0xf4f1e4)
    k:tri(x-w,y,z, a-w*0.09,y-h*0.62,z, a,u,z,lime)
    k:tri(b,v,z, b+w*0.30,y-h*0.56,z, x+w,y,z,lime)
    k:tri(a,u,z, a,y-h*0.88,z, tip,y-h,z,lime)
end

-- Join two mitred edges of the sheet metal. On a drive the opening faces up.
local function rim(k,w,h,z,u,v,d,color,flat)
    local function strip(a,b,c,e,p,q,r,t)
        if flat then
            k:tri(a,z,-b, c,z,-e, p,d,-q,color)
            k:tri(a,z,-b, p,d,-q, r,d,-t,color)
        else
            k:tri(a,b,z, c,e,z, p,q,d,color)
            k:tri(a,b,z, p,q,d, r,t,d,color)
        end
    end
    strip(-w,-h, w,-h, u,-v, -u,-v)
    strip(w,-h, w,h, u,v, u,-v)
    strip(w,h, -w,h, -u,v, u,v)
    strip(-w,h, -w,-h, -u,-v, -u,v)
end

-- The two bespoke houses have a flush balcony. The pavilions project beyond their glazing.
local function scupper(k,b)
    local seed,p = b.seed,b.palette
    local side = math.floor(seed/7)%2==0 and 1 or -1
    local x = side*(b.w/2-0.69-seed%11*0.076)
    local y = Form.pitch+(b.interior and 0.105 or 0)-0.081
    local z = b.interior and b.d/2 or Form.of(b)[0].z2+0.38
    local edge,metal = k:at(x,y,z),seed%3==0 and bronze or zinc
    Paint.face(edge,0,0,0.004,0.228,0.084,0x3d413e)
    rim(edge,0.108,0.036,0,0.102,0.030,0.021,metal)
    rim(edge,0.102,0.030,0.021,0.083,0.016,0.021,metal)
    rim(edge,0.083,0.016,0.021,0.078,0.011,0.009,metal-0x302d28)
    Paint.face(edge,0,0,0.009,0.156,0.022,0x212725)
    runoff(k,x,y-0.042,z+0.005,0.091,0.123+seed%7*0.01,p.trim,seed)
end

-- The worn top of each beach pebble tilts independently of its footprint in the soil.
local function stones(k,bed,count)
    local seed,y = bed.seed,0.4725
    local start = bed.x+bed.w*(math.floor(seed/13)%9-4)*0.073
    for i=1,count do
        local id = seed+17*i
        local x = start+(i-(count+1)/2)*0.139+id%3*0.007
        local z = bed.z+0.245+id%4*0.018
        local r,d = 0.043+id%5*0.005,0.023+id%3*0.007
        local dx,dz = r*(id%5-2)*0.12,d*(id%7-3)*0.1
        local a,h,b = x-r*0.42,y+d*0.77,z+dz*0.54
        local c,t,e = x+r*0.16,y+d*(0.58+id%4*0.072),z+d*0.47
        local f,v,g = x+r*0.37,y+d*(0.67+id%6*0.032),z-d*0.28
        local color = shingle[id%4+1]
        k:tri(x-r,y,z+dz, x+dx,y,z+d, a,h,b,color)
        k:tri(x+dx,y,z+d, c,t,e, a,h,b,color)
        k:tri(x+dx,y,z+d, x+r,y,z-dz, c,t,e,color)
        k:tri(x+r,y,z-dz, f,v,g, c,t,e,color)
        k:tri(x+r,y,z-dz, x-dx,y,z-d, f,v,g,color)
        k:tri(x-dx,y,z-d, a,h,b, f,v,g,color)
        k:tri(x-dx,y,z-d, x-r,y,z+dz, a,h,b,color)
        k:tri(a,h,b, c,t,e, f,v,g,color+0x090806)
    end
end

-- A small folded hood shades the overflow slot just below the planter's chamfer.
local function overflow(k,bed,p)
    local x,z = bed.x+bed.w*(bed.seed%7-3)*0.094,bed.z+0.425
    Paint.face(k,x,0.389,z+0.005,0.097,0.026,0x212725)
    k:tri(x-0.053,0.406,z, x-0.049,0.398,z+0.018, x+0.049,0.398,z+0.018,p.metal)
    k:tri(x-0.053,0.406,z, x+0.049,0.398,z+0.018, x+0.053,0.406,z,p.metal)
    Paint.face(k,x,0.395,z+0.018,0.098,0.006,p.metal)
    runoff(k,x,0.376,z+0.005,0.046,0.079+bed.seed%5*0.008,p.stone,bed.seed)
end

-- A slotted drain on the drive or folded leaves caught at the last flat paving joint.
local function joint(k,b)
    local p,seed = b.path,b.seed
    local side = b.beds[1].x<0 and -1 or 1
    if b.garage then
        local x,z = p.center-side*(p.w/2-0.25),p.flat-0.096
        local grate,metal = k:at(x,0.105,z),seed%3==0 and bronze or zinc
        Paint.sheet(grate,0,0.004,0,0.314,0.134,0x272e2d)
        rim(grate,0.149,0.061,0,0.125,0.043,0.010,metal,true)
        for i=-1,1 do Paint.sheet(grate,i*0.068,0.010,0,0.034,0.086,metal) end
        return
    end
    if math.floor(seed/5)%2==1 then side=-side end
    for i=0,1+seed%2 do
        local id = seed+i*19
        local x,z = side*(p.w/2-0.15-i*0.165),p.flat-0.018-id%3*0.032
        local u,v = (id%11-5)*0.014,-0.072-id%5*0.009
        local a,c = x+u*0.48,z+v*0.48
        local l,r = a-v*0.22,c+u*0.22
        local m,n = a+v*0.17,c-u*0.17
        local h = 0.114+id%3*0.002
        local color = leaves[id%4+1]
        k:tri(x,0.105,z, l,0.108,r, a,h,c,color)
        k:tri(a,h,c, l,0.108,r, x+u,0.111,z+v,color+0x100904)
        k:tri(x+u,0.111,z+v, m,0.106,n, a,h,c,color-0x0b0906)
        k:tri(a,h,c, m,0.106,n, x,0.105,z,color-0x15120c)
    end
end

return function(k,b)
    if b.home=="villa" then scupper(k,b) end
    joint(k,b)
    for _,bed in ipairs(b.beds) do
        if bed.seed%4>=2 or b.garage then stones(k,bed,b.garage and 2 or 3-b.seed%2) end
        if bed.seed%4<2 or b.garage then overflow(k,bed,b.palette) end
    end
end
