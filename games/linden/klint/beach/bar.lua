local Hatch = require("games.linden.places.summer.hatch")
local Site = require("games.linden.klint.beach.site").bar
local M = require("games.linden.scenery.materials")
local Bar = {id="klintsandglass",name="Sandglass",label="Theke auf dem Sonnendeck",
    stock={"water","coffee","cola","beer","pastry"},parts={}}
local petrol,sand = 0x1f4a4f,0xe7d3ae
local paint,trim = M.wear+sand,M.wear+petrol
local sill = 1.08

-- The till lies in the middle of the service window.
Bar.x,Bar.z = Site.x+0.92,Site.z

for i,p in ipairs(Hatch.parts) do
    local w,d,h = unpack(p)
    Bar.parts[i] = {p.x or 0,p.z or 0,w,d,h,0}
end

-- The signet is an hourglass. Two triangles meet between two bars.
local function signet(k,size,color)
    local w,h = size*0.34,size*0.42
    for side=-1,1,2 do
        k:tri(-side*w,side*h,0,0,0,0,side*w,side*h,0,color)
        k:box(0,side*(h+size*0.06),0,w*2.3,size*0.08,0.012,color)
    end
end

-- Paper cups, a brass tap and a tray of glasses stand on the counter.
local function counter(k)
    for i=0,2 do
        k:post(-1.12+i*0.12,sill,0.86,0.036,0.1+0.05*i,sand,0.043,9)
    end
    k:post(0.95,sill,0.84,0.034,0.3,0xb08d5a,nil,8)
    k:rod(0.95,sill+0.27,0.84,0.95,sill+0.25,0.99,0.016,0xb08d5a,6)
    k:box(0.52,sill+0.012,0.9,0.42,0.024,0.28,M.wear+0x8a6845)
    for i=0,5 do
        k:post(0.4+i%3*0.12,sill+0.024,0.84+math.floor(i/3)*0.12,0.028,0.13,M.pane+0xdfe9e6,0.036,8)
    end
end

-- Bottles and folded towels fill two shelves on the back wall beside the staff entrance.
local function shelves(k)
    local tints = {0x6f8f6a,0xc88d4c,0x9fc0bd,0xb5543c}
    for side=-1,1,2 do
        for level=0,1 do
            local y = 1.25+level*0.48
            k:box(side*1.06,y,-0.83,0.82,0.035,0.24,M.wear+0x8a6845)
            for i=-2,2 do
                k:post(side*1.06+i*0.15,y+0.018,-0.83,0.036,0.2,tints[(i+level+side)%4+1],0.034,7)
                k:post(side*1.06+i*0.15,y+0.218,-0.83,0.014,0.08,tints[(i+level+side)%4+1],nil,5)
            end
        end
    end
end

function Bar.draw(k)
    Hatch.draw(k,paint,trim)
    if k.detail>1 then return end
    signet(k:at(1.69,1.35,0,90),1.1,petrol)
    if k.detail>0 then return end
    signet(k:at(-0.72,2.48,1.415),0.15,sand)
    counter(k)
    shelves(k)
end

function Bar.sign(fonts)
    fonts.serif:sign(Bar.name,Site.x+1.43,Site.y+2.48,Site.z,0.17,Site.yaw,sand,0.02)
end

return Bar
