local M = require("games.linden.scenery.materials")
local mark = require("games.linden.klint.houses.marks")
local Frame = require("games.linden.scenery.city.frame")
local Lost = require("games.linden.scenery.traces.models.lost")
local iron, trim = M.iron+0x303434, 0xaaa593
local cans = {0x903626,0xd38736,0xb7b2a1,0x356362,0x84392d,0x466481}

-- The wall of cold drinks uses one shared rack and short rows of cans.
local function drinks(k,z)
    k:box(6.52,1.22,z-6.82,0.89,2.44,5.64,iron)
    for i = 0,3 do
        local v = z-4.72-i*1.4
        k:box(6.06,1.29,v,0.055,1.82,1.31,0x171f20)
        k:box(5.96,2.19,v,0.25,0.04,1.27,0x01c2ebed)
        for j = 0,4 do
            local y = 0.39+j*0.35
            k:box(5.95,y,v,0.28,0.044,1.32,trim)
            for n = -3,3 do
                local c = cans[(i*3+j+math.floor(n/3))%#cans+1]
                k:tube(5.94,y+0.022,v+n*0.17,5.94,y+0.284,v+n*0.17,0.071,0.071,7,c)
            end
        end
        k:box(5.84,1.3,v+0.67,0.064,1.86,0.065,iron)
        k:box(5.78,1.22,v+0.61,0.06,0.65,0.04,trim)
    end
end

return function(k,site,z)
    if site.till then
        local side = site.till/3
        k:box(side*3.54,0.48,z-2.51,4.4,0.75,0.063,site.color)
        mark(k,site,side*3.54,0.48,z-2.46)
        if site.id=="rookmist" then
            local counter = {x=k.b.x+4.65,y=k.b.y+0.94,z=k.b.z+z-3,yaw=0}
            local display = Frame.new(k.g,{x=0,z=0},counter,k.detail)
            for i=-1,1 do Lost.rucksack(display:at(i*0.52,0,0,i*12)) end
        end
        return
    end
    k:box(-5.615,0.42,z-6.51,0.052,0.34,1.83,site.color)
    k:box(-3.65,2.41,z-11.02,3.8,0.26,0.052,site.color)
    for _,x in ipairs({2.43,4.65}) do
        k:box(x,0.48,z-2.51,2.18,0.75,0.063,site.color)
        mark(k,site,x,0.48,z-2.46)
    end
    for s = -1,1,2 do
        for i = 0,3 do
            k:box(s*2.15,0.43+i*0.305,z-5.87,0.95,0.07,0.16,iron)
            for j = -2,2 do
                k:box(s*2.15+j*0.181,0.58+i*0.305,z-5.87,0.153,0.23,0.089,cans[(i+math.abs(j))%#cans+1])
            end
        end
    end
    drinks(k,z)
end
