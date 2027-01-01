local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local Sites = require("games.linden.klint.hospitality.sites")
local Live = require("games.linden.scenery.traces.models.live")
local Interior = {}
local designs = require("games.linden.klint.hospitality.rooms")
local walls = {
    pier=M.brick+0xa5755f, lowell=M.plaster+0x622a32, sideb=M.brick+0x543b50,
    ninth=M.plaster+0xe5cf9f, cutler=M.plaster+0xe5d9bb, blue=M.plaster+0x203953, moon=M.brick+0x7b5541,
}

local function details(k,p)
    if p.id=="ninth" then
        for i=0,13 do
            for j=0,5 do k:box(i-6.5,0.012,-0.5-i%2-j*2,0.996,0.004,0.996,0x353639) end
        end
    elseif p.id=="sideb" then
        Live.plattenkiste(k:at(5.15,1.09,-7.94))
        Live.verstaerker(k:at(5.92,0.01,-8.19))
        for i=-4,4 do
            k:box(3.88+i*0.56,2,-11.963,0.39,1+(i*i+2)%6*0.24,0.058,
                i%2==0 and 0x18f48c5e or 0x18b969c7)
        end
    elseif p.id=="blue" or p.id=="lowell" then
        for side=-1,1,2 do
            for i=1,7 do
                k:box(side*6.92,2.29,-i*1.5,0.06,2.34,0.042,p.brand.ink)
                k:box(side*6.88,2.49,-i*1.5,0.061,0.72,0.079,0x01000000+p.light)
            end
        end
    end
    if designs[p.id] then designs[p.id].draw(k) end
end

function Interior.draw(k,p)
    local wall = walls[p.id]
    local floor = p.id=="ninth" and 0xe7d8c0 or M.planks+(p.id=="cutler" and 0xa57951 or 0x644331)
    k:box(0,-0.05,-6,14,0.12,12,floor)
    k:box(0,3.83,-6,14,0.16,12,0x999486)
    Rooms.draw(k,0,wall,floor)
    for side=-1,1,2 do
        k:box(side*7.02,1.87,-6,0.054,3.76,12,wall)
        k:box(side*6.974,0.55,-6,0.074,1.1,12,M.planks+p.brand.color)
        k:box(side*6.948,1.1,-6,0.09,0.047,12,p.brand.ink)
        k:box(side*3.98,0.55,-11.975,5.94,1.1,0.05,M.planks+p.brand.color)
        k:box(side*3.98,1.1,-11.966,5.94,0.047,0.068,p.brand.ink)
    end
    for i=1,4 do k:box(0,3.67,1-i*3,14,0.16,0.15,M.planks+p.brand.color) end
    if p.id=="moon" then designs.moon.build(k) end
    if k.detail==0 then details(k,p) end
end

-- Clubs and Lowell supply the service wall depth. Only their canopies cast a street halo.
function Interior.lamp(renderer,p,seam)
    return function(u,y,v,r,color,level)
        local x,z = Sites.point(p,u,v)
        if not seam or v>0 then return renderer:light(x,y,z,r,color,level,true) end
        if v< -seam then
            -- Offset room bounce and reach the edges of the WC before its shadow map is ready.
            r,level = r*1.12,level/1.6
        else
            level = level*(v> -5 and 0.76 or 0.71)
        end
        renderer:light(x,y,z,r,color,level,false)
    end
end

function Interior.lights(renderer,p,power)
    local lamp = Interior.lamp(renderer,p,p.id=="lowell" and Rooms.seam)
    for side=-1,1,2 do
        lamp(3.76*side,2.46,-2,5.8,p.light,1.15)
        lamp(3.76*side,2.46,-8,6.6,p.light,1.37)
        lamp(3.08*side,2.58,-Rooms.seam-2.44,4.2,0xffefcf,0.95)
    end
    lamp(0,2.67,-Rooms.seam-2.29,3.6,0xffefcf,0.8)
    if power>0 then lamp(0,2.57,1.34,5,p.light,power*1.5) end
end

return Interior
