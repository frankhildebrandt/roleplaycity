local M = require("games.linden.scenery.materials")
local upper = require("games.linden.klint.houses.avenue.upper")
local Avenue = {}
local iron, brass = M.iron+0x252928, 0xc49962
local stone = M.exterior(M.concrete)
local colors = {
    hotel = {0x452332, 0x21342d, 0x482922, 0x242c3c},
    bank = {0x182e36, 0x292a29, 0x302a23, 0x2a3732},
    offices = {0x253038, 0x313336, 0x343032, 0x344442},
    residences = {0x293d32, 0x342832, 0x28343b, 0x47382f},
}

-- Only the Crown Point landmark and the hotel by Ravenmere Park carry names.
function Avenue.profile(b, seed)
    if b.style == "finance" and b.h == 175 then
        return {kind="bank", brand="Ashvault",
            sign={x=0,y=3.54,z=b.d/2+2.07,height=0.39,color=0xffdda1}}
    elseif b.style == "luxury" and b.seed == 99944 then
        return {kind="hotel", brand="Hotel Orwyn",
            sign={x=0,y=3.54,z=b.d/2+2.07,height=0.34,color=0xffdda1,serif=true}}
    end
    if b.style == "luxury" then
        return {kind=seed%4 == 0 and "hotel" or "residences"}
    end
    return {kind=seed%7 == 0 and "hotel" or seed%3 == 0 and "bank" or "offices"}
end

-- A cut diamond on the hotel canopy and three rising bars on the bank.
local function emblem(k, x, z, hotel)
    if hotel then
        k:box(x,3.54,z, 0.32,0.32,0.05, brass,math.pi/4)
        k:box(x,3.54,z+0.03, 0.17,0.17,0.04, iron,math.pi/4)
    else
        for i = -1,1 do
            k:panel(x+i*0.14,3.54+i*0.046,z,0.09,0.32+i*0.092,brass)
        end
    end
end

-- Fit the fascia around the existing cantilever and retain the clear door height.
local function marquee(k, b, p, color, w, z)
    local hotel = p.kind == "hotel"
    local deep = p.brand or hotel
    local h = deep and 0.67 or 0.43
    k:box(0,3.54,z+1.93, w+0.24,h,0.21, color)
    for s = -1,1,2 do
        k:box(s*(w/2+0.05),3.54,z+0.87, 0.13,h-0.02,2.06, color)
    end
    if p.brand then
        emblem(k,-w/2+0.53,z+2.061,hotel)
    end
    if k.detail > 0 then return end
    local edge = p.kind == "offices" and 0x929998 or brass
    for s = -1,1,2 do
        k:box(0,3.54+s*(h/2-0.042),z+2.04, w+0.28,0.046,0.048, edge)
        k:tube(s*(w/2-0.24),3.59,z+1.74, s*(w/2-0.24),4.65,z-0.16, 0.033,0.033,5,edge)
    end
    if hotel then
        local n = math.floor(w*1.35)
        for i = -n,n do
            k:box(i*(w/2-0.1)/n,3.19,z+1.91, 0.086,0.075,0.086, 0x01ffcb83)
        end
    end
end

local function topiary(k, x, z, seed)
    local h = 1.33+seed%9*0.055
    k:tube(x,0.07,z, x,0.66,z, 0.24,0.34,8,iron)
    k:tube(x,0.61,z, x,0.68,z, 0.36,0.36,8,brass)
    k:tube(x,0.67,z, x,h,z, 0.045,0.04,5,M.bark+0x574133)
    k:tube(x,0.91,z, x,h,z, 0.17,0.34,7,M.leaves+0x273c29)
    k:tube(x,h,z, x,h+0.52,z, 0.34,0.075,7,M.leaves+0x3c5135)
end

-- Projecting hotel banners sit beyond the shades at the outermost piers.
local function banner(k, x, z, color, seed)
    local h = 2.12+math.floor(seed/23)%7*0.21
    local y = 4.74+h
    k:box(x,y,z+0.84, 0.083,0.091,2.06, brass)
    k:box(x,y-h/2,z+1.36, 0.042,h,0.87, M.wear+color%0x1000000)
    if k.detail > 0 then return end
    for i = 0,1 do
        k:box(x,4.87+i*0.14,z+1.36, 0.061,0.065,0.89, brass)
    end
    k:box(x,y-0.76,z+1.36, 0.066,0.38,0.38, brass,nil,math.pi/4)
end

-- Follow the ground-floor bay spacing on either side of the lobby.
local function bays(k, b, p, color, z)
    local gap = b.style == "finance" and 4.5 or 3.4
    local span = b.w/2-gap-0.32
    local count = math.floor(span/2.63)
    local hotel = p.kind == "hotel"
    local bank = p.kind == "bank"
    local stride = 1+math.floor(p.seed/17)%2
    for s = -1,1,2 do
        if hotel then banner(k,s*(b.w/2-0.39),z,color,p.seed) end
        if (hotel or p.kind == "residences") and k.detail == 0 and b.w >= 17 then
            topiary(k,s*(gap-0.56),z+0.79,p.seed)
        end
        if count > 0 then
            local x = s*(gap+span/2)
            k:box(x,3.35,z+0.06, span-0.32,0.39,0.43, color)
            if k.detail == 0 then
                k:panel(x,3.26,z+0.296,span-0.43,0.041,hotel and 0x01ffd696 or brass)
                for i = 0,count-1,stride do
                    local u = s*(gap+i*span/count)
                    k:box(u,1.88,z+0.035, 0.36,3.68,0.39,bank and stone+0x786952 or color)
                    k:box(u,0.46,z+0.064, 0.45,0.79,0.52,iron)
                    if bank or hotel then
                        k:panel(u,2,z+0.25,0.075,2.17,brass)
                    end
                end
            end
        end
    end
end

function Avenue.draw(k, b, p)
    local palette = colors[p.kind]
    local tint = p.brand and palette[1] or palette[math.floor(p.seed/7)%#palette+1]
    local color = M.iron+tint
    local w = b.style == "finance" and 7.6 or 5.3
    if not b.club then
        marquee(k,b,p,color,w,b.d/2)
        bays(k,b,p,color,b.d/2)
    end
    if b.style ~= "finance" then upper(k,b,p,color) end
end

return Avenue
