local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local tenement = require("games.linden.klint.houses.residential.tenement")
local estate = require("games.linden.klint.houses.residential.estate")
local Residential = {}

local styles = {tenement = tenement, estate = estate}
local metal = M.palette(M.iron, {0x344946, 0x633931, 0x35414b, 0x5b483a, 0x47483f, 0x343338})
local iron, brass = M.iron+0x282b2a, M.iron+0x977449
local fabric = M.palette(M.wear, {0xb7af9a, 0x793f38, 0x506273, 0x948664, 0x4e5e56})

local function variant(b, seed)
    local list = styles[b.style]
    return list[seed%#list+1]
end

function Residential.profile(b, seed)
    return {kind = variant(b,seed).kind}
end

-- Keep the door, entry phone and lamp exposed inside the new surround.
local function entrance(k, f)
    local z = f.z
    local style = math.floor(f.seed/41)%3
    if style == 0 then
        k:box(0,3.21,z+0.38, 2.92,0.19,1.31,f.trim)
        k:tri(-1.39,3.29,z+1, 1.39,3.29,z+1, 0,3.74,z+1,f.paint)
        for s = -1, 1, 2 do
            k:box(s*0.69,3.52,z+0.53, 1.51,0.11,1.08,f.trim,-s*0.315)
            k:box(s*1.03,1.49,z+0.06, 0.26,3.04,0.48,f.trim)
            if k.detail == 0 then
                k:box(s*1.03,0.22,z+0.08, 0.37,0.6,0.56,f.base)
                k:box(s*1.03,2.81,z+0.11, 0.39,0.19,0.57,f.trim)
            end
        end
    elseif style == 1 then
        k:box(0,3.12,z+0.65, 3.19,0.24,1.71,f.paint)
        k:box(0,3.04,z+1.52, 3.22,0.055,0.065,brass)
        for s = -1, 1, 2 do
            k:tube(s*1.38,3.78,z, s*1.38,3.22,z+1.41, 0.033,0.033,5,iron)
        end
    else
        k:box(0,3.2,z+0.33, 3.74,0.27,1.23,f.base)
        for s = -1, 1, 2 do
            k:box(s*1.72,1.55,z+0.12, 0.23,3.1,0.64,f.paint)
            k:box(s*1.72,2.41,z+0.46, 0.13,0.6,0.09,0x01dfb77d)
        end
    end
    if k.detail > 0 then return end
    k:panel(0,0.54,z+0.155, 1.41,0.76,f.paint)
    k:panel(0,0.22,z+0.17, 1.37,0.09,brass)
    k:box(0,2.56,z+0.16, 1.49,0.074,0.09,f.paint)
end

local function planter(k, x, y, z, seed)
    k:box(x,y,z, 1.29,0.26,0.38,M.exterior(M.planks)+0x53392d)
    k:box(x,y+0.11,z, 1.34,0.066,0.42,iron)
    for i = -1, 1 do
        local h = 0.31+(seed+i*3)%7*0.055
        local green = i == 0 and 0x4c6032 or 0x344b2e
        k:tube(x+i*0.39,y+0.12,z, x+i*0.46,y+h,z+0.04, 0.23,0.095,5,M.leaves+green)
    end
end

-- Sheets hang from their own poles, clear of the fire escape.
local function laundry(k, x, y, z, seed)
    for s = -1, 1, 2 do
        k:box(x+s*1.23,y,z+0.41, 0.047,0.048,1.12,iron)
    end
    k:box(x,y,z+0.94, 2.49,0.024,0.023,iron)
    for i = -1, 1 do
        local h = 0.55+(seed+2*i)%5*0.13
        k:sheet(y, function()
            k:box(x+i*0.74,y-h/2,z+0.96, 0.65,h,0.039,fabric[(seed+i)%#fabric+1])
            k:panel(x+i*0.74,y-h+0.08,z+0.994, 0.65,0.044,0xbfb8a2)
        end)
    end
end

-- Choose a sash without boards or an air conditioner, using the key from levels.lua.
local function clearFloor(b, f, floor)
    local column = f.x < 0 and 1 or math.floor(2*f.half/f.gap+0.5)
    for i = 0, f.floors-1 do
        local row = (floor+i)%f.floors
        local key = b.seed+(row+1)*83+column*3+math.floor(f.z-0.12)
        if key%7 ~= 0 and key%9 ~= 0 then return row end
    end
end

-- Match the floor lines and balcony widths used by windows.lua and levels.lua.
function Residential.draw(k, b, p)
    local scheme = Masonry.scheme(b)
    local rise = b.h-0.39-4.12
    local floors = math.max(1,math.floor(rise/3.2+0.5))
    local seed = p.seed
    local side = math.floor(seed/193)%2 == 0 and 1 or -1
    local f = {
        z = b.d/2, half = b.w/2-0.12, rise = rise, floors = floors, step = rise/floors,
        seed = seed, paint = metal[math.floor(seed/5)%#metal+1], trim = scheme.trim, base = scheme.base,
    }
    if not b.club then entrance(k,f) end
    if b.style == "tenement" then
        if b.seed%3 ~= 1 then side = 1-b.seed%3 end
        f.gap = 2*f.half/math.max(2,math.floor(2*f.half/2.85))
        f.x = side*(f.half-f.gap/2)
    else
        f.x = side*f.half*0.6
    end
    local projection = variant(b,seed).draw(k,f)
    if k.detail > 0 then return end
    local floor = math.floor(seed/97)%math.min(floors,4)
    if b.style == "estate" then
        local y = 4.12+floor*f.step
        planter(k,f.x,y+1.19,f.z+1.12,seed)
        if seed%3 ~= 0 then laundry(k,-f.x,y+2.42,f.z,seed) end
        return
    end
    if not projection then floor = clearFloor(b,f,floor) end
    if not floor then return end
    local y, z = 4.12+floor*f.step, f.z+(projection or 0)
    if math.floor(seed/13)%2 == 0 then
        laundry(k,f.x,y+2.29,z,seed)
    else
        planter(k,f.x,y+0.21*f.step+0.19,z+0.22,seed)
    end
end

return Residential
