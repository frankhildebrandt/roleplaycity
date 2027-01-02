local Morrow = require("games.linden.klint.houses.morrow")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local glaze = require("games.linden.scenery.glazing")
local M = require("games.linden.scenery.materials")
local mark = require("games.linden.klint.houses.marks")
local stores = require("games.linden.klint.stores")
local groceries = require("games.linden.klint.houses.market")
local Outfitter = require("games.linden.klint.houses.outfitter")
local report = require("games.linden.klint.lamp")
local Retail = {}
local iron, brass = M.iron+0x282d2e, 0xb18a54

-- Only the street-level shop is hollow. The wings and rear remain solid up to the roof.
function Retail.fit(cell, b)
    if b.facing~=1 or b.levels or b.shop then return end
    for _, site in ipairs(stores) do
        if site.origin.x==b.x and site.origin.z==b.z+b.d/2 then
            local x,z = b.x,site.origin.z
            b.store = site
            local diner = site.mark=="fork"
            local depth = diner and Morrow.back or site.till and Rooms.back or 12
            cell.venues = {{target=site,x=x,z=z-depth/2,rx=diner and 9 or 7,rz=depth/2}}
            local function solid(u,v,w,d,h,y)
                cell.solids[#cell.solids+1] = {x=x+u,z=z+v,w=w,d=d,h=h,y=y or 0,volume=true}
            end
            local function section(start,finish,width)
                local v = -(start+finish)/2
                solid(0,v,width,finish-start,b.h-3.75,3.75)
                for s=-1,1,2 do
                    solid(s*(b.w+width)/4,v,(b.w-width)/2,finish-start,b.h)
                end
            end
            solid(0,-(b.d+depth)/2,b.w,b.d-depth,b.h)
            section(0,diner and Morrow.front or depth,14)
            if diner then
                section(Morrow.front,depth,18)
                Morrow.fit(solid)
            end
            if site.till then Rooms.fit(solid) end
            for s = -1,1,2 do
                solid(s*4.1,0,5.8,0.22,3.75)
            end
            if site.id=="klintrook" then solid(6.4,-6.82,1.2,5.64,2.44) end
            if site.mark=="vane" then Outfitter.fit(solid) end
            return true
        end
    end
end

-- Keep the surrounding masonry flush with the neighbouring apartment bays.
function Retail.opening(face)
    for s = -1,1,2 do
        local width = face.half-7
        face.kit:panel(s*(7+width/2),1.81,face.offset,width,4.62,face.color)
    end
    face.bottom = 4.12
end

local function room(k, site, z)
    local market, diner = site.mark=="rook", site.mark=="fork"
    local backing = diner and M.brick+0x895244 or M.plaster+(market and 0xcac5ad or 0x686461)
    local floor = market and M.concrete+0xada997 or M.planks+(diner and 0x684636 or 0x46382f)
    local d = diner and Morrow.front or 12
    local center = z-d/2
    k:box(0,-0.05,center,14,0.12,d,floor)
    -- Stop the ceiling inside the shop fascia, behind the building's cornice.
    k:box(0,3.88,center-0.1,14.4,0.26,d-0.2,market and 0xbab9ad or 0x393532)
    if diner then Morrow.draw(k,z)
    elseif site.till then Rooms.draw(k,z,backing,floor)
    else k:box(0,1.87,z-12.1,14.4,3.76,0.2,backing) end
    for s = -1,1,2 do
        k:box(7.1*s,1.87,center,0.2,3.76,d,backing)
        k:box(6.98*s,0.52,center-0.1,0.04,1.02,d-0.2,M.planks+site.color)
        k:box(6.96*s,1.05,center-0.1,0.08,0.04,d-0.2,site.ink)
    end
    if k.detail > 0 then return end
    for i = -2,2 do
        k:box(i*2.88,3.67,center,0.105,0.16,d,iron)
        for j = 1,3 do
            local v = z-4*j+2
            k:box(i*2.88,3.54,v,0.21,0.12,market and 2.15 or 0.21,iron)
            k:box(i*2.88,3.46,v,0.17,0.04,market and 2.07 or 0.17,0x01000000+site.light)
        end
    end
    if site.service == "shop" then
        k:box(3,0.57,z-2.51,1.31,0.69,0.047,site.color)
        mark(k,site,3,0.57,z-2.47)
    end
    if market then
        groceries(k,site,z)
        for i = -6,6 do k:joint(i,0.013,z-6,0.018,12,0.45) end
        for i = 1,11 do k:joint(0,0.013,z-i,13.92,0.018,0.45) end
    elseif not diner then
        for i = -3,3 do
            k:box(i*1.95,1.85,z-11.97,0.075,3.7,0.075,iron)
        end
        if site.mark=="vane" then Outfitter.draw(k,site,z) end
    end
end

local function canopy(k, site, z)
    if site.mark == "fork" then
        for s = -1,1,2 do
            k:box(s*4.14,2.77,z+0.69,5.46,0.09,1.5,site.color,0,0.29)
            k:box(s*4.14,2.47,z+1.39,5.46,0.2,0.07,site.color)
            k:box(s*4.14,2.38,z+1.43,5.4,0.034,0.04,site.ink)
            for _,u in ipairs({1.56,6.72}) do
                k:tube(s*u,2.14,z,s*u,2.48,z+1.36,0.027,0.027,6,brass)
            end
        end
    elseif site.mark ~= "rook" then
        k:box(0,2.91,z+0.97,3.45,0.16,2.3,iron)
        k:box(0,2.91,z+2.13,3.39,0.042,0.04,brass)
        for s = -1,1,2 do k:tube(1.65*s,3.17,z+0.36,1.65*s,2.94,z+1.83,0.02,0.02,6,brass) end
    else
        k:box(0,2.95,z+0.55,14.1,0.13,1.34,site.color)
        k:box(0,2.95,z+1.24,14,0.067,0.055,0x01ffae38)
        k:box(5.5,2.19,z+0.17,1.83,0.76,0.07,0x192323)
        for s = -1,1,2 do k:box(5.5+s*0.68,2.69,z+0.17,0.02,0.48,0.02,iron) end
    end
end

function Retail.draw(k,b)
    local site,z = b.store,b.d/2
    room(k,site,z)
    k:box(0,3.49,z,14.42,1.05,0.7,site.color)
    k:box(0,3.04,z+0.36,14.32,0.044,0.048,site.ink)
    k:box(0,2.9,z,2.48,0.2,0.22,iron)
    k:box(0,0.023,z+0.99,2.64,0.044,2.01,0x313236)
    for s = -1,1,2 do
        k:box(s*4.04,0.19,z,5.68,0.38,0.24,site.color)
        k:box(s*4.04,0.405,z,5.68,0.05,0.29,iron)
        k:box(s*4.1,2.5,z,5.8,0.066,0.12,iron)
        k:box(s*4.1,1.69,z,5.7,2.56,0.012,M.pane+0xffffff)
        glaze(k,s*4.1,1.69,z,5.7,2.56)
        for i = 0,2 do
            k:box(s*(1.25+i*1.9),1.71,z,i==0 and 0.1 or 0.063,2.58,0.13,iron)
        end
        k:box(s*7,1.5,z,0.24,3,0.51,site.color)
        k:box(s*7,1.51,z+0.26,0.029,2.96,0.034,site.ink)
    end
    canopy(k,site,z)
    mark(k,site,-6.18,3.51,z+0.37)
end

function Retail.label(fonts,site)
    local x,z = site.origin.x,site.origin.z
    local market = site.mark=="rook"
    if site.mark=="fork" then Morrow.label(fonts,x,z) end
    local font = (market or site.sans) and fonts.bold or fonts.serif
    font:sign(site.brand or site.name,x,3.53,z+0.397,0.62,0,site.ink,0.055,market and 2 or 0)
    if market then
        fonts.bold:sign("24/7",x+5.5,2.19,z+0.23,0.48,0,0xff9834,0.025,4)
        if site.id=="klintrook" then
            fonts.bold:sign("FRESH BREAD",x-3.65,2.41,z-10.97,0.16,0,site.ink,0.02)
        end
    end
end

function Retail.lights(renderer,cell)
    if not cell.venues then return end
    local site = cell.venues[1].target
    if site.hospitality or site.service or not site.light then return end
    local x,z = site.origin.x,site.origin.z
    for s = -1,1,2 do
        for _,v in ipairs({-2.6,-8.7}) do
            report(renderer,x+3.45*s,3.19,z+v,6.9,site.light,1.38,false)
        end
    end
    if site.mark=="fork" then Morrow.lights(renderer,x,z) end
    if site.till then Rooms.lights(renderer,x,z) end
    renderer:light(x,2.65,z+1.23,5.3,site.light,1.12,true)
end

return Retail
