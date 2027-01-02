local M = require("games.linden.scenery.materials")
local mark = require("games.linden.klint.motors.marks")
local flanks = require("games.linden.klint.motors.flanks")
local fronts = require("games.linden.klint.motors.fronts")
local works = require("games.linden.klint.rooftops.works")
local iron,steel = M.iron+0x282f32,M.iron+0x707a7b
local panel,glass = M.plaster+0xd8d7cb,M.pane+0xa0c7d1
local height = 6.4
local glazed = {new=true,used=true,tuner=true,cycles=true,classic=true}

local function reveal(b,x,z,w,h,color,style)
    b:door(x,z+0.255,w,h,style)
    b:wall(x,(height+h)/2,z,w,height-h,0.32,color)
    for side=-1,1,2 do
        b:box(x+side*(w/2+0.068),h/2,z+0.18,0.146,h,0.29,iron)
    end
    b:box(x,h+0.126,z+0.22,w+0.43,0.25,0.51,iron)
    b:box(x,h+0.062,z+0.48,w-0.16,0.038,0.012,0x01ffdf92,1)
end

-- Keep the tracks for the sliding gates outside the glazed bays.
local function windows(b,x,z,w,sill,top,color)
    b:wall(x,sill/2,z,w,sill,0.3,color)
    b:wall(x,(sill+top)/2,z,w,top-sill,0.063,glass)
    b:wall(x,(top+height)/2,z,w,height-top,0.32,color)
    local n = math.ceil(w/2.5)
    for i=0,n do b:box(x+(i/n-0.5)*w,(sill+top)/2,z,0.094,top-sill,0.21,iron,2) end
    b:box(x,top-0.62,z,w,0.076,0.17,iron,2)
    b:box(x,sill,z,w-0.02,0.092,0.43,steel,2)
end

local function office(b,p)
    local z = p.office
    for s=-1,1,2 do
        b:wall(s*3.16,1.52,z+0.1,4.48,3.04,0.2,panel)
        b:box(s*3.16,0.45,z+0.214,4.49,0.9,0.035,p.paint)
        b:box(s*3.16,1,z+0.219,4.5,0.073,0.045,p.ink)
        b:light(s*3.08,2.36,z-2.44,4.3,0xffefd7,0.86)
    end
    b:door(0,z+0.295,1.84,2.4,"entry")
    b:wall(0,2.72,z+0.1,1.84,0.64,0.2,p.paint)
    b:box(0,2.765,z+0.227,2.87,0.47,0.085,p.paint)
    b:sign("OFFICE   /   WC",0,2.77,z+0.278,0.218,p.ink)
    b:wall(0,1.52,z-4.41,2.76,3.04,0.18,panel)
    b:light(0,2.72,z-2.25,4,0xffecda,0.74)
end

local function covering(k,x,z,seed)
    works(k:at(x,0,z),48.4,21.5,6.78,seed,{{x=-12,z=0,w=5,d=4.2},{x=12,z=0,w=5,d=4.2}})
end

local function roof(b,p)
    local z = p.front-10.5
    b:wall(0,6.59,z,49.12,0.38,22.26,M.roof+0x464e50)
    b:box(0,6.38,z,47.98,0.03,21,M.iron+0x3c4447)
    for _,x in ipairs({-17,-8,0,8,17}) do
        b:box(x,6.16,z,0.25,0.48,21,iron,2)
        for _,v in ipairs({z-4.5,z+5.88}) do
            b:box(x,5.8,v,0.57,0.19,3.4,steel,1)
            b:box(x,5.698,v,0.48,0.033,3.24,0x01000000+p.light,1)
            b:light(x,5.47,v,9.3,p.light,1.36)
        end
    end
    b:part(covering,0,z,#p.name)
    for _,x in ipairs({-12,12}) do
        b:box(x,7.18,z,3.9,0.8,3.19,steel,2)
        b:box(x,7.59,z,4.03,0.093,3.26,iron,2)
        for i=1,5 do b:box(x,6.78+i*0.124,z+1.6,3.58,0.068,0.062,iron,1) end
    end
end

local function fascia(b,p)
    local z = p.front+0.35
    b:box(0,5.24,z,24.37,1.98,0.53,p.paint)
    b:box(0,4.37,z+0.285,24.22,0.08,0.074,p.ink)
    b:box(0,6.74,z-0.1,49.22,0.27,0.865,p.paint)
    if p.kind=="new" then
        b:prop("autohaus_fassadenschild",0,z+0.265,0,4.57)
    else
        local shift = #p.name*0.383+0.58
        b:part(mark,-shift,z+0.312,p)
        b:sign(p.name,1.05,5.18,z+0.298,1.06,p.ink)
    end
    b:box(0,3.35,z+1,7.12,0.24,2.57,p.paint)
    b:box(0,3.34,z+2.297,7.1,0.062,0.054,p.ink)
    b:light(0,3.08,z+1,5.53,p.light,0.86)
end

return function(b,p)
    local z = p.front
    local modern = p.kind=="new"
    local open = glazed[p.kind]
    local color = modern and panel or M.exterior(M.brick)+(p.wall or 0x7d5140)
    b:box(0,-0.044,z-10.5,48,0.102,21,modern and M.flags+0xc6c5ba or M.concrete+0x848582)
    b:wall(0,height/2,z-21,48.32,height,0.32,color)
    for s=-1,1,2 do
        if modern then
            b:wall(s*24,0.31,z-10.5,0.29,0.62,21,p.paint)
            b:wall(s*24,3.5,z-10.5,0.082,5.8,21,glass)
            for i=0,9 do b:box(s*24,3.2,z-i*2.33,0.23,6.4,0.21,iron) end
        else
            b:wall(s*24,height/2,z-10.5,0.32,height,21,color)
        end
        reveal(b,s*17,z,6.4,4.05,p.paint,"gate")
        windows(b,s*7.5,z,12.6,open and 0.39 or 1.48,4.09,color)
        b:wall(s*22.1,height/2,z,3.8,height,0.32,color)
    end
    reveal(b,0,z,2.4,2.65,color,"entry")
    flanks(b,p,color)
    fascia(b,p)
    roof(b,p)
    office(b,p)
    if fronts[p.kind] then fronts[p.kind](b,p) end
end
