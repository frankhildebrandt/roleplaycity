local glaze = require("games.linden.scenery.glazing")
local M = require("games.linden.scenery.materials")
local Sites = require("games.linden.klint.hospitality.sites")
local Front = {}
local iron = M.iron+0x323336
local marks = {}

function marks.pier(k,c)
    k:cord(0.026,c,{-0.24,0.06,0, 0.15,0.06,0, 0.11,-0.17,0, -0.17,-0.17,0, -0.24,0.06,0})
    k:loop(0.2,-0.02,0,0.09,0.07,0.024,c,true,8)
    k:rod(-0.25,-0.25,0,0.22,-0.25,0,0.022,c)
    for i=-1,1 do k:rod(i*0.122,0.16,0,i*0.122+0.052,0.29,0,0.019,c) end
end

function marks.ninth(k,c)
    k:cord(0.026,c,{-0.31,0.05,0,0.31,0.05,0,0.13,-0.21,0,-0.13,-0.21,0,-0.31,0.05,0})
    for s=-1,1,2 do k:rod(s*0.092,0.14,0,s*0.092+0.05,0.26,0,0.021,c) end
end

function marks.lowell(k,c)
    k:cord(0.026,c,{-0.29,0.23,0,0.29,0.23,0,0,-0.03,0,-0.29,0.23,0})
    k:rod(0,-0.03,0,0,-0.26,0,0.022,c)
    k:rod(-0.16,-0.26,0,0.16,-0.26,0,0.022,c)
end

function marks.cutler(k,c)
    k:loop(0,0,0,0.209,0.31,0.033,c,true,16)
    k:cord(0.022,c,{0.04,0.28,0,0.069,0.14,0,-0.069,-0.14,0,-0.04,-0.28,0})
end

function marks.sideb(k,c)
    for i=1,3 do k:loop(0,0,0,i*0.104,i*0.104,0.018,c,true,20) end
    k:rod(0.31,0.28,0,0.13,-0.08,0,0.026,c)
end

function marks.blue(k,c)
    k:loop(0,0.122,0,0.153,0.153,0.024,c,true,16)
    for i=1,2 do
        local y = -0.135*i
        k:cord(0.021,c,{-0.31,y,0,-0.14,y+0.047,0,0.14,y,0,0.31,y+0.047,0})
    end
end

-- A record and an arrow at the alley mouth guide guests around the east corner.
local function alley(k,p)
    local x = p.house.w/2
    local sign = k:at(x-0.98,2.68,-p.house.d-0.09,180)
    local neon = 0x18000000+p.brand.ink
    sign:box(0,0,0,1.93,0.93,0.15,p.brand.color)
    marks.sideb(sign:at(0.43,0,0.086),neon)
    sign:cord(0.035,neon,{-0.4,0.22,0.09, -0.69,0,0.09, -0.4,-0.22,0.09})
    sign:rod(-0.67,0,0.09,-0.07,0,0.09,0.035,neon)
    for i=1,5 do k:box(x+0.07,3.22,-(i-0.5)*p.house.d/5,0.12,0.069,4.45,neon) end
end

local function canopy(k,p)
    local brand = p.brand
    local cafe = p.id=="pier" or p.id=="cutler"
    local stripe = cafe and 0xf6e8ca or 0x18000000+brand.ink
    for s=-1,1,2 do
        local x = s*4.06
        k:box(x,2.88,0.66,5.51,0.109,1.32,brand.color)
        k:box(x,2.784,1.29,5.49,0.208,0.065,brand.color)
        k:box(x,2.687,1.34,5.49,0.032,0.034,stripe)
        if cafe then
            for i=-4,4 do
                k:box(x+i*0.604,2.942,0.66,0.21,0.012,1.32,stripe)
                k:box(x+i*0.604,2.82,1.333,0.21,0.25,0.023,stripe)
            end
        end
    end
end

function Front.draw(k,p)
    local color = p.brand.color
    k:box(0,3.415,0.027,14.06,0.95,0.54,color)
    if p.id=="ninth" then
        k:box(8.43,3.415,0.027,2.8,0.95,0.54,color)
        k:box(8.425,3,0.311,2.79,0.039,0.047,p.brand.ink)
    end
    k:box(0,2.79,0,2.42,0.274,0.26,iron)
    k:box(0,0.018,0.67,2.42,0.032,1.64,iron)
    for s=-1,1,2 do
        k:box(s*4.05,0.253,0,5.9,0.506,0.24,color)
        k:box(s*4.05,0.53,0,5.91,0.07,0.35,iron)
        k:box(s*4.05,2.8,0,5.91,0.3,0.23,color)
        k:box(s*4.05,1.61,0,5.9,2.12,0.011,M.pane+0xffffff)
        glaze(k,s*4.05,1.61,0,5.9,2.12)
        for i=0,3 do k:box(s*(1.15+i*1.93),1.6,0,i==0 and 0.1 or 0.073,2.11,0.151,iron) end
    end
    k:box(0,3,0.311,13.93,0.039,0.047,p.brand.ink)
    if marks[p.id] then marks[p.id](k:at(-5.84,3.466,0.353),0x18000000+p.brand.ink) end
    if p.id=="sideb" then alley(k,p) end
    if p.id~="moon" then canopy(k,p) end
end

-- From afar a dark wall close behind the panes stands for the room.
function Front.backdrop(k)
    k:box(0,1.33,-0.5,13.9,2.7,0.1,M.iron+0x16171c)
end

function Front.label(fonts,p)
    if p.id=="moon" then return end
    local x,z = Sites.point(p,0,0.324)
    fonts[p.brand.font]:sign(p.name,x,3.47,z,0.55,p.yaw,p.brand.ink,0.053,2)
end

return Front
