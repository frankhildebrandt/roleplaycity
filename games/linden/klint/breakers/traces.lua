local Form = require("games.linden.klint.breakers.form")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local shingle = M.palette(M.rock,{0x8b908c,0xd5c8af,0x716b60,0xb7af9b})
local leaves = M.palette(M.wear,{0x8d734d,0x777a4e,0xab905f,0x757054})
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

-- The two bespoke houses have a flush balcony. The pavilions project beyond their glazing.
local function scupper(k,b)
    local seed,p = b.seed,b.palette
    local side = math.floor(seed/7)%2==0 and 1 or -1
    local x = side*(b.w/2-0.69-seed%11*0.076)
    local y = Form.pitch+(b.interior and 0.105 or 0)-0.081
    local z = b.interior and b.d/2 or Form.of(b)[0].z2+0.38
    k:box(x,y,z+0.006,0.206,0.06,0.032,seed%3==0 and bronze or zinc)
    Paint.face(k,x,y,z+0.026,0.166,0.031,0x272d2c)
    runoff(k,x,y-0.03,z+0.005,0.091,0.135+seed%7*0.01,p.trim,seed)
end

-- A few pieces of beach shingle pressed into the exposed soil in front of the shrubs.
local function stones(k,bed)
    local seed,y = bed.seed,0.4725
    local start = bed.x+bed.w*(math.floor(seed/13)%9-4)*0.073
    for i=-1,1+seed%2 do
        local id = seed+17*i
        local x,z = start+i*0.139+id%3*0.007,bed.z+0.245+id%4*0.018
        local r,d = 0.043+id%5*0.005,0.023+id%3*0.007
        local u,h = x+r*(id%7-3)*0.14,y+d*0.88
        local color = shingle[id%4+1]
        k:tri(x-r,y,z, x,y,z+d, u,h,z,color)
        k:tri(x,y,z+d, x+r,y,z, u,h,z,color)
        k:tri(x+r,y,z, x,y,z-d, u,h,z,color)
        k:tri(x,y,z-d, x-r,y,z, u,h,z,color)
    end
end

-- A slotted drain on the drive or folded leaves caught at the last flat paving joint.
local function joint(k,b)
    local p,seed = b.path,b.seed
    local side = b.beds[1].x<0 and -1 or 1
    if b.garage then
        local x,z = p.center-side*(p.w/2-0.25),p.flat-0.096
        Paint.sheet(k,x,0.109,z,0.31,0.13,seed%3==0 and bronze or zinc)
        for i=-2,2 do Paint.sheet(k,x+i*0.055,0.113,z,0.024,0.087,0x323836) end
        return
    end
    if math.floor(seed/5)%2==1 then side=-side end
    for i=0,1+seed%2 do
        local id = seed+i*19
        local x,z = side*(p.w/2-0.15-i*0.165),p.flat-0.018-id%3*0.032
        local u,v = (id%11-5)*0.014,-0.072-id%5*0.009
        local a,c = x+u/2,z+v/2
        local color = leaves[id%4+1]
        k:tri(x,0.105,z, a-v*0.22,0.119,c+u*0.22, x+u,0.107,z+v,color)
        k:tri(x+u,0.107,z+v, a+v*0.17,0.112,c-u*0.17, x,0.105,z,color-0x15120c)
    end
end

return function(k,b)
    if b.home=="villa" then scupper(k,b) end
    joint(k,b)
    for _,bed in ipairs(b.beds) do
        if bed.seed%4>=2 or b.garage then stones(k,bed) end
        if bed.seed%4<2 or b.garage then
            local x,z = bed.x+bed.w*(bed.seed%7-3)*0.094,bed.z+0.425
            Paint.face(k,x,0.389,z+0.005,0.097,0.026,b.palette.metal)
            runoff(k,x,0.376,z+0.005,0.046,0.079+bed.seed%5*0.008,b.palette.stone,bed.seed)
        end
    end
end
