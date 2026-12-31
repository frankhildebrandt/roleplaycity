local M = require("games.linden.scenery.materials")
local Prints = require("games.linden.klint.houses.studios.prints")
local Studios = {}
local iron, rust, zinc = M.iron+0x25292b, M.iron+0x794634, M.iron+0x676863
local paper, cloth = M.wear+0xcebc98, M.wear
local colors = {0xc06c45,0x538881,0xb08a48,0x9a4146,0x697897,0x917455}
local kinds = {"painting studio","sculpture studio","nightclub","publisher","textile studio","photo studio"}

-- Only the 25 m loft on the airport approach carries the publisher's name.
function Studios.profile(b,seed)
    if b.w==25 and b.d==14 and b.seed==5771 then
        return {kind="publisher",brand="Rookfold Press",
            sign={x=0.36,y=3.48,z=b.d/2+0.54,height=0.42,color=0xf5dfb6}}
    end
    return {kind=kinds[seed%#kinds+1]}
end

-- Pivoting steel shades over the tall north-light windows.
local function atelier(k,f)
    local depth = 0.74+f.key%6*0.095
    for i=1,math.min(f.floors,2+f.key%3) do
        local y = 4.12+(i-0.18)*f.step
        local x = f.x
        k:box(x,y,f.z+depth/2,f.w,0.12,depth+0.26,zinc)
        k:box(x,y-0.09,f.z+depth+0.13,f.w+0.04,0.22,0.087,f.paint)
        if k.detail==0 then
            for s=-1,1,2 do
                local u = x+s*f.w*0.42
                k:tube(u,y-0.79,f.z-0.1,u,y,f.z+depth,0.041,0.041,5,iron)
            end
            for j=-2,2 do k:box(x+j*f.w/5,y-0.075,f.z+depth/2,0.052,0.094,depth,iron) end
        end
    end
end

-- A surviving freight jib over the former foundry's loading bay.
local function foundry(k,f)
    local x,z = f.x,f.z
    local y = 4.12+f.step*math.min(f.floors-0.27,1.9+f.key%3)
    local drop = 1.31+f.key%5*0.31
    k:box(x,y-0.78,z,0.42,2.25,0.48,rust)
    k:box(x,y,z+1.07,0.15,0.36,2.45,iron)
    k:tube(x,y-1.74,z+0.14,x,y-0.13,z+1.64,0.104,0.104,4,rust)
    k:box(x,y-0.32,z+1.98,0.46,0.45,0.48,M.iron+0xb0833e)
    k:tube(x,y-0.47,z+1.98,x,y-drop,z+1.98,0.042,0.042,5,iron)
    if k.detail>0 then return end
    for s=-1,1,2 do
        k:box(x,y+s*0.18,z+1.07,0.37,0.063,2.49,rust)
        k:box(x+s*0.13,y-0.31,z+2.23,0.059,0.39,0.05,iron,0.31)
    end
    local hook = y-drop
    k:box(x,hook,z+1.98,0.22,0.26,0.22,zinc)
    k:tube(x,hook,z+1.98,x-0.13,hook-0.29,z+1.98,0.054,0.054,6,iron)
    k:tube(x-0.13,hook-0.29,z+1.98,x+0.15,hook-0.34,z+1.98,0.054,0.054,6,iron)
    k:tube(x+0.15,hook-0.34,z+1.98,x+0.21,hook-0.17,z+1.98,0.054,0.028,6,iron)
end

-- A low marquee slips under the first fire escape. The blade reads along the street.
local function club(k,f)
    local x,z = f.x,f.z
    local neon = f.key%2==0 and 0x01fa5141 or 0x0154c7bb
    local height = 2.8+f.key%5*0.29
    k:box(0,3.15,z+0.79,6.12,0.26,1.76,iron)
    k:box(0,3.18,z+1.68,6.16,0.06,0.055,neon)
    k:box(x,3.74+height/2,z+0.96,0.29,height,1.21,iron)
    k:box(x,3.74+height/2,z+1.58,0.073,height-0.15,0.056,neon)
    for s=-1,1,2 do
        k:box(x,3.74+height*(0.5+s*0.36),z+0.2,0.12,0.117,0.85,zinc)
        if k.detail==0 then
            for i=-2,2 do
                local h = height*(0.24+(f.key+i*i+4*i)%7*0.093)
                k:box(x+s*0.154,3.74+height/2,z+0.96+i*0.203,0.042,h,0.063,neon)
            end
        end
    end
    if k.detail==0 then
        for i=-7,7 do k:box(i*0.39,3.029,z+1.49,0.077,0.051,0.081,0x01ffba71) end
    end
end

-- Oversized cloth-bound spines, each with a separate foil rule and title block.
local function publisher(k,f,p)
    local z = f.z
    for i=-1,1 do
        local x = f.x+i*0.68
        local h = math.min(f.step*(0.78+(f.key+i*3)%5*0.088),f.floors*f.step-0.98)
        k:box(x,4.35+h/2,z+0.16,0.64,h,0.59,i==0 and f.paint or cloth+0x323d3e)
        if k.detail==0 then
            k:panel(x,4.62,z+0.47,0.61,0.064,paper)
            k:panel(x,4.13+h,z+0.47,0.61,0.045,paper)
            k:panel(x,3.76+h,z+0.47,0.43,0.49,M.iron+0xa88752)
        end
    end
    if not p.brand then return end
    k:box(0,3.48,z+0.28,6.22,0.74,0.44,M.iron+0x1e3032)
    for i=-1,1 do
        k:box(-2.61+i*0.138,3.48,z+0.515,0.102,0.46-i*0.068,0.035,0xe39c54,i==1 and 0.21 or 0)
    end
end

-- Weighted samples hang at different lengths from a single projecting rail.
local function textiles(k,f)
    local w = f.w/4
    local y = 4.12+math.min(f.floors,2+f.key%3)*f.step-0.84
    k:box(f.x,y,f.z+0.63,f.w,0.095,0.12,iron)
    for s=-1,1,2 do k:box(f.x+s*f.w*0.44,y,f.z+0.26,0.093,0.1,0.74,iron) end
    for i=-1,1 do
        local x = f.x+i*w*1.12
        local h = (y-4.47)*(0.65+(f.key+3*i)%7*0.055)
        k:box(x,y-h/2,f.z+0.64,w,h,0.048,i==0 and paper or f.paint)
        if k.detail==0 then
            k:box(x,y-h,f.z+0.64,w+0.04,0.087,0.099,iron)
            for j=1,3 do
                k:panel(x,y-h+j*0.168,f.z+0.679,w,0.056,i==0 and f.paint or paper)
            end
        end
    end
end

-- A glazed darkroom bay with a circular safelight and film perforations.
local function darkroom(k,f)
    local x,z = f.x,f.z
    local y = 4.12+f.step/2
    local h = f.step*0.76
    k:box(x,y,z+0.11,f.w,h,0.48,iron)
    k:tube(x,y,z+0.34,x,y,z+0.48,0.93,0.93,12,zinc)
    k:tube(x,y,z+0.46,x,y,z+0.53,0.76,0.71,12,iron)
    k:tube(x,y,z+0.52,x,y,z+0.56,0.45,0.45,12,0x01b43221)
    if k.detail>0 then return end
    for s=-1,1,2 do
        for i=-3,3 do k:panel(x+s*(f.w/2-0.18),y+h*i/8,z+0.365,0.15,h*0.061,paper) end
    end
end

local draw = {
    ["painting studio"]=atelier, ["sculpture studio"]=foundry, nightclub=club,
    publisher=publisher, ["textile studio"]=textiles, ["photo studio"]=darkroom,
}

-- A cast-iron surround ties together the windows of the former freight lift.
local function lift(k,f)
    local x,z = -f.x-0.16,f.z
    local floors = math.min(f.floors,2+math.floor(f.key/5)%5)
    local h = floors*f.step-0.64
    local enamel = M.iron+f.paint%0x1000000
    for s=-1,1,2 do
        local u = x+s*f.w/2
        k:box(u,4.12+h/2,z+0.14,0.19,h,0.58,iron)
        if k.detail==0 then
            k:box(u,4.12+h/2,z+0.44,0.072,h-0.19,0.068,enamel)
            k:box(u,4.26,z+0.19,0.29,0.31,0.66,zinc)
        end
    end
    k:box(x,4.12+h,z+0.25,f.w+0.41,0.26,0.72,iron)
    k:box(x,4.31+h,z+0.19,f.w*0.72,0.17,0.55,enamel)
    for i=1,floors-1 do
        local y = 4.12+i*f.step
        k:box(x,y,z+0.08,f.w,0.74,0.49,enamel)
        if k.detail==0 then
            k:panel(x,y,z+0.34,f.w-0.48,0.54,iron)
            for j=-2,2 do k:panel(x+j*f.w/7,y,z+0.36,0.077,0.4,zinc) end
        end
    end
end

-- Follow the outer factory bay in windows.lua, away from the central escape and end downpipe.
function Studios.draw(k,b,p)
    local width,rise = b.w-0.24,b.h-4.51
    local pitch = width/math.max(2,math.floor(width/4))
    local floors = math.max(1,math.floor(rise/4+0.5))
    local key = math.floor(p.seed/#kinds)
    local side = key%2==0 and 1 or -1
    local paint = cloth+colors[math.floor(key/2)%#colors+1]
    local f = {x=side*(width-pitch)/2,z=b.d/2,w=pitch*0.59,step=rise/floors,floors=floors,
               key=math.floor(key/12),paint=paint}
    draw[p.kind](k,f,p)
    if floors>=2 and (b.w>=22 or f.key%5<3) then lift(k,f) end
    if b.club then return end
    if p.kind=="nightclub" or p.kind=="publisher" or f.key%4==0 then
        Prints.case(k,b,b.seed%2==0 and -1 or 1,paint,f.key)
    end
    if k.detail==0 and f.key%3==1 then Prints.tag(k,f.z,f.key,paint) end
end

return Studios
