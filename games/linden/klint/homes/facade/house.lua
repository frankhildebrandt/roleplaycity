local Aprons = require("games.linden.klint.homes.aprons")
local Clapboard = require("games.linden.klint.homes.facade.clapboard")
local Deck = require("games.linden.klint.homes.facade.deck")
local Gutters = require("games.linden.klint.homes.facade.gutters")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Lodge = require("games.linden.klint.homes.facade.lodge")
local Portal = require("games.linden.klint.homes.facade.portal")
local Skin = require("games.linden.klint.homes.facade.skin")
local top = require("games.linden.klint.rooftops")
local brick,render,stone = M.exterior(M.brick),M.exterior(M.plaster),M.exterior(M.concrete)
local boards = M.exterior(M.planks)
local iron = M.iron+0x394142
local white,cream,black = M.iron+0xd2ccbc,M.iron+0xbcae90,M.iron+0x23282a

local skins = {
    slab={{wall=stone+0x8f8b80,trim=stone+0xb6b0a0,base=brick+0x6b4136,roof=M.roof+0x43494a}},
    render={{wall=render+0xb39d78,trim=stone+0xd0c5ae,base=brick+0x775245,roof=M.roof+0x4a4c49}},
    motel={{wall=render+0xd9cdb4,trim=M.iron+0x2f6f70,roof=M.roof+0x3f4a4c}},
    terrace={
        {wall=brick+0x70524a,trim=stone+0xa89c84,roof=M.roof+0x3e4648,frame=white,shutter=0x2b3a35},
        {wall=brick+0xbdb39d,trim=stone+0x8f8674,roof=M.roof+0x503f38,frame=black,cap=true},
        {wall=brick+0x5e4138,trim=stone+0x7a6250,roof=M.roof+0x3b4244,frame=cream,cap=true},
        {wall=brick+0x7c8c88,trim=stone+0xc4bfb0,roof=M.roof+0x474a4b,frame=white},
        {wall=brick+0x84736a,trim=stone+0xb7ab92,roof=M.roof+0x43474a,frame=black,shutter=0x2e3d50},
        {wall=render+0xb59f76,trim=stone+0xcfc4aa,roof=M.roof+0x54443c,frame=M.iron+0x5a2f29,cap=true},
        {wall=brick+0x785c53,trim=brick+0x5b3c33,roof=M.roof+0x3e4648,frame=cream},
    },
    clapboard={
        {wall=0x9ba79f,trim=0xd6d1c3,roof=M.roof+0x474d50,timber=true,shutter=0x2f443c},
        {wall=0xbcae8a,trim=0xdcd3bd,roof=M.roof+0x54443c,timber=true,cap=true},
        {wall=0x6f8088,trim=0xd3d1c8,roof=M.roof+0x3d4547,timber=true,shutter=0x2d3b47},
        {wall=0x6c4a43,trim=0xd0c6b2,roof=M.roof+0x43474a,timber=true,cap=true},
        {wall=0xc4bfb0,trim=0x4f5e59,roof=M.roof+0x4b4f50,timber=true,shutter=0x3a4a45},
    },
    trailer={
        {wall=M.iron+0xcfd2cb,trim=M.iron+0x4e7480,roof=M.iron+0xa9aeaa},
        {wall=M.iron+0xcdbf9f,trim=M.iron+0x7d4a38,roof=M.iron+0xb0aa98},
        {wall=M.iron+0x9fb2a8,trim=M.iron+0xe0dccb,roof=M.iron+0x969d99},
        {wall=M.salt+0xb5ad9c,trim=M.iron+0x5a5f52,roof=M.salt+0x8d8878},
    },
}

local function flat(k,b,y,colors)
    local front,rear = b.d/2+0.35,-b.d/2-(b.layout=="gallery" and 1.85 or 0.35)
    k:box(0,y+0.13,(front+rear)/2,b.w+0.7,0.26,front-rear,colors.trim)
    k:box(0,y+0.3,(front+rear)/2,b.w+0.4,0.1,front-rear-0.3,colors.roof)
    top(k,{x=0,z=(front+rear)/2,w=b.w+0.3,d=front-rear-0.4},y+0.35,"works",b.seed,{wall=colors.wall,trim=colors.trim},
        b.name and {Lodge.footing(b)})
end

-- A brick ground floor, a course below every storey and corner piers divide the long plain walls of the gallery houses.
local function divide(k,b,top,colors)
    for n=1,b.top do k:box(0,b.heights[n]-0.14,0,b.w+0.14,0.2,b.d+0.14,colors.trim) end
    for s=-1,1,2 do
        k:box(s*(b.w/2-0.28),(top+b.heights[0])/2,b.d/2,0.6,top-b.heights[0],0.16,colors.trim)
    end
end

-- At the two ends of a row the roof and its gable stay just behind the face of the side wall.
local function pitched(k,b,y,colors)
    local rise = b.d*(b.type=="row" and 0.27 or 0.34)
    local length,overhang = b.w+(b.shared and 0 or 0.5),0.3
    local left,right = b.shared and not b.shared.left and 0.005 or 0,b.shared and not b.shared.right and 0.005 or 0
    k:gable((left-right)/2,0,length-left-right,b.d+2*overhang,y,y+rise,colors.timber and Clapboard.tone(colors.wall,k.detail) or colors.wall,colors.roof,true)
    if colors.timber then Clapboard.gable(k,length,b.d+2*overhang,y,y+rise,colors.wall) end
    Gutters.draw(k,b,y,length,overhang)
    if k.detail>1 then return end
    local x = (b.seed%2-0.5)*(b.w-1.4)
    k:box(x,y+rise*0.75,-b.d*0.16,0.62,rise+1.1,0.62,M.exterior(M.brick)+0x704b41)
end

-- A mobile home stands on blocks behind a skirt, with an aluminium roof and a drawbar.
local function chassis(k,b,colors)
    local top = b.heights[0]+2.5
    k:box(0,top+0.07,0,b.w+0.14,0.14,b.d+0.14,colors.trim)
    k:box(0,top+0.19,0,b.w-0.2,0.12,b.d-0.5,colors.roof)
    if k.detail>1 then return end
    k:box(0,b.heights[0]-0.1,0,b.w+0.04,0.12,b.d+0.04,colors.trim)
    k:box(b.w/2+0.7,0.36,0,1.4,0.1,0.12,iron)
    k:box(b.w/2+1.3,0.2,0,0.1,0.4,0.1,iron)
end

local function fence(k,b,color)
    for _,s in ipairs(b.plans[0].spaces) do
        if s.kind=="garden" then
            for side=0,1 do
                local x = side==0 and s.x1 or s.x2
                k:box(x,0.62,(s.z1+s.z2)/2,0.05,1.24,s.z2-s.z1,color)
            end
            local lawn,terrace = Aprons.garden(s)
            k:box(lawn.x,lawn.top-0.01,lawn.z,lawn.w,0.02,lawn.d,M.grass+0x5f7244)
            k:box(terrace.x,terrace.top-0.025,terrace.z,terrace.w,0.05,terrace.d,M.pavers+0x9b9486)
        end
    end
end

return function(g,origin,b,detail)
    local h = {kind="block",style="estate",seed=b.seed,x=b.x-origin.x,y=b.y,z=b.z-origin.z,facing=b.facing,w=b.w,d=b.d,h=6}
    local k = Kit.new(g,h,detail)
    if detail==0 then k.furniture = origin.furniture end
    local first = g:vertexCount()
    local list = skins[b.skin]
    local colors = list[math.floor(b.seed+b.number/2)%#list+1]
    local trailer = b.layout=="trailer"
    local top = b.heights[b.top]+(trailer and 2.5 or b.pitch)
    local ground = colors.base and setmetatable({wall=colors.base},{__index=colors})
    if ground and detail<3 then divide(k,b,top,colors) end
    for n=0,b.top do
        local low = n==0 and -0.4 or b.heights[n]
        Skin.storey(k,b,n,low,b.heights[n+1] or top,n==0 and ground or colors)
        if detail<3 then Deck.draw(k,b,n) end
    end
    if trailer then chassis(k,b,colors)
    elseif b.layout=="gallery" then
        flat(k,b,top,colors)
        if b.name then Lodge.draw(k,b,top) end
    else pitched(k,b,top,colors) end
    if detail<3 then
        for _,d in ipairs(b.plans[0].doors) do
            if d.style=="house" then Portal.draw(k,b,d,b.d/2,colors.trim,colors.timber and colors.roof) end
        end
        if b.layout=="cottage" then fence(k,b,boards+0x7d6a50) end
        Portal.steps(k,b)
        g:wallUV(first,h.x,h.y,h.z,h.w,h.d)
    end
end
