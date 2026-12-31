local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Marks = require("games.linden.klint.clubs.marks")
local Threshold = require("games.linden.klint.clubs.threshold")
local Front = {}
local iron,brass = M.iron+0x2b2c33,M.iron+0xb08a58

-- A narrow strip of glass between the slats reveals the coloured floor through the factory wall.
local function louvers(k,s,b)
    local glow = 0x18000000+b.ink
    for i=0,9 do
        local x = s*(2.53+i*0.44)
        local h = 0.53+(i*7%5)*0.26
        local fin = k:at(x,2.77-h/2,0.11,-s*19)
        fin:bevel(0,0,0,0.31,h,0.17,iron,0.017)
        fin:rod(-0.122,0.024-h/2,0.09,0.122,0.024-h/2,0.09,0.019,i%3==0 and 0x189656ff or glow,6)
    end
    k:bevel(s*4.57,0.67,0.14,4.78,0.115,0.3,iron,0.033,0.014)
    if k.detail>0 then return end
    for i=0,6 do
        k:post(s*(2.6+i*0.66),0.06,0.157,0.024,0.56,M.iron+0x575361)
    end
end

-- Scalloped brass fanlights echo the upholstered alcoves inside the salon.
local function fanlights(k,s,b)
    local lamp = 0x18000000+b.ink
    for i=1,3 do
        local x = s*(1.46+i*1.57)
        k:post(x,0.68,0.042,0.041,2.08,brass,nil,8)
        for side=-1,1,2 do
            k:rod(x,1.73,0.08,x+side*0.72,2.52,0.08,0.027,brass,8)
        end
        k:post(x,1.61,0.148,0.078,0.39,lamp,0.116,k.detail==0 and 16 or 8)
        k:post(x,1.565,0.124,0.132,0.047,brass,0.12,k.detail==0 and 16 or 8)
        if k.detail==0 then k:post(x,1.986,0.148,0.12,0.023,brass,0.114,16) end
    end
    k:bevel(s*4.57,0.72,0.118,4.78,0.073,0.32,brass,0.056,0.012,true)
    k:box(s*4.57,2.54,0.084,4.78,0.044,0.087,brass)
end

-- The salon's lacquered panels and polished mullions match the brass around the parquet.
local function bay(k,s,b,lining)
    local record = b.mark=="record"
    local metal = record and iron or M.lacquer+0xc59b5d
    local x = s*4.57
    k:box(s*1.67,1.36,0,1.14,2.72,0.22,lining)
    k:box(x,0.34,0,4.76,0.68,0.29,lining)
    k:box(x,1.71,0,4.72,2.09,0.014,M.pane+(record and 0xd6e3ff or 0xfff0d7))
    for i=0,3 do k:bevel(s*(2.22+1.57*i),1.71,0,0.095,2.12,0.16,metal,0.011) end
    k:box(s*6.96,1.37,0,0.14,2.74,0.3,metal)
    if record then louvers(k,s,b) else fanlights(k,s,b) end
end

local function canopy(k,b)
    local record = b.mark=="record"
    local width = record and 6.4 or 8.3
    local metal = record and iron or brass
    local glow = 0x18000000+b.ink
    k:bevel(0,3.22,0.88,width,0.93,1.55,M.iron+b.color,record and 0.048 or 0.19,0.044,true)
    k:bevel(0,3.65,0.88,width+0.07,0.072,1.59,metal,record and 0.06 or 0.21,0.013,true)
    k:rod(0.13-width/2,2.8,1.664,width/2-0.13,2.8,1.664,0.023,glow,8)
    Marks[b.mark](k:at(0.66-width/2,3.235,1.693),glow)
    for s=-1,1,2 do
        k:box(s*0.76,2.746,1.08,0.74,0.042,0.096,glow)
        local x = s*(width/2-0.32)
        k:rod(x,3.66,1.4,x,4.37,-0.13,0.038,metal,8)
        if k.detail==0 then k:rod(x,4.37,-0.14,x,4.37,-0.054,0.118,metal,12) end
    end
end

-- The two lips overlap the closed stile by 1.5 mm. Rebate both faces for the travelling grips.
local function pocket(k,s,metal)
    for face=-1,1,2 do
        local depth = face>0 and 0.166 or 0.116
        k:box(s*1.179,1.357,Threshold.track+face*0.19,0.172,2.7,0.032,metal)
        k:box(s*1.27,1.359,Threshold.track+face*(0.079+depth/2),0.04,2.716,depth,iron)
    end
    -- Fold the inner return along the parked leaf to screen grazing views past the grip recess.
    k:box(s*1.75,1.358,Threshold.track-0.089,0.94,2.708,0.012,iron)
end

local function jamb(k,s,b)
    local metal = b.mark=="record" and iron or brass
    pocket(k,s,metal)
    k:bevel(s*1.165,1.34,0,0.14,2.68,0.32,iron,0.017)
    k:bevel(s*1.26,1.39,0.181,0.155,2.61,0.146,metal,0.019)
    k:post(s*1.26,0.32,0.263,0.027,2.33,0x18000000+b.light,nil,8)
    if k.detail>0 then return end
    k:bevel(s*1.26,0.172,0.193,0.174,0.289,0.17,metal,0.011)
    for i=1,5 do
        Paint.face(k,s*(1.215+i%3*0.022),0.09+0.021*i,0.28,0.016+i%4*0.012,0.005,0xb19a75,9-i*5)
    end
end

function Front.draw(k,p)
    local b = p.brand
    local ruby = b.mark=="stone"
    local lining = (b.mark=="finch" and M.lacquer or M.iron)+b.color
    k:box(0,3.28,0,14,1.22,0.27,lining)
    for s=-1,1,2 do
        if ruby then
            -- The original red canopy, curtains and blade are part of Ruby Alley.
            k:box(s*4.05,1.335,0.05,5.9,2.67,0.34,lining)
        else
            bay(k,s,b,lining)
        end
        jamb(k,s,b)
    end
    k:bevel(0,2.75,0.12,2.6,0.16,0.36,iron,0.015)
    if not ruby then canopy(k,b) end
    Threshold.draw(k,p)
    local metal = b.mark=="record" and iron or brass
    for s=-1,1,2 do k:bevel(s*0.965,1.205,-17.916,0.12,2.39,0.06,metal,0.011) end
    k:bevel(0,2.445,-17.916,2.08,0.118,0.06,metal,0.012)
    k:bevel(0,2.763,-17.953,0.86,0.354,0.095,M.iron+b.color,0.021)
end

function Front.label(fonts,p)
    local o,b = p.origin,p.brand
    if b.mark~="stone" then
        local font = fonts[b.font]
        local size = math.min(0.52,(b.mark=="record" and 4.1 or 5.86)/font:width(b.name,1,0.064))
        font:sign(b.name,o.x+0.32,3.235,o.z+1.683,size,0,b.ink,0.064,3)
    end
    fonts.bold:sign("WC",o.x,2.76,o.z-17.891,0.204,0,b.ink,0.055)
end

return Front
