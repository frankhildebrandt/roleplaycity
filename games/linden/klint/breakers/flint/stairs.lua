local shaft = require("games.linden.klint.breakers.shaft")
local Glass = require("games.linden.klint.breakers.glazing")
local Site = require("games.linden.klint.breakers.flint.site")
local M = require("games.linden.scenery.materials")
local Stairs = {}
local x,w,front,back,turn = Site.centre,Site.width,Site.front,Site.back,Site.turn
local wood,metal,glass = M.planks+0xb37a4e,M.iron+0x21242a,Glass.screen(225)
local depth = (front-turn)/Site.count
local span = front-back

-- The avatar radius reaches the slab from the penultimate tread on each return.
local function slab(box,wall,n,rise)
    local level = Site.levels[n]
    local a,b,c,d = unpack(level)
    local function strip(l,r,u,v)
        local cx,cz = (l+r)/2,(u+v)/2
        local slab = wall(cx,level.y-0.177,cz,r-l,0.326,v-u,M.plaster+0x36393a)
        local top = level.y-0.007
        if n==1 then
            local edge = math.min(r,math.max(l,Site.galleryEdge))
            if l<edge then box((l+edge)/2,top,cz,edge-l,0.014,v-u,M.concrete+0xd4caba).tiled = true end
            if edge<r then box((edge+r)/2,top,cz,r-edge,0.014,v-u,M.flags+0xd4caba) end
        else
            box(cx,top,cz,r-l,0.014,v-u,M.planks+0x966347)
        end
        box(cx,level.y-0.34,cz,r-l-0.18,0.012,v-u-0.18,M.plaster+0xf8f2e7)
        return slab
    end
    strip(a,b,c,back)
    strip(a,b,front,d).step = 2*rise+0.001
    strip(a,x-w,back,front)
    strip(x+w,b,back,front)
end

local function flight(box,wall,n)
    local y = Site.levels[n].y
    local h = Site.levels[n+1].y-y
    local mid,rise = y+h/2,h/(2*Site.count)
    slab(box,wall,n+1,rise)
    for side=-1,1,2 do
        local u = x+side*w
        shaft(box,wall,u,mid,front,back,h,metal,glass)
        for i=1,Site.count do
            local z = front-depth*(i-0.5)
            local top = y+(side==1 and i or 2*Site.count-i+1)*rise
            box(x+side*w/2,top-rise/2,z,w,rise,depth,wood)
            box(x+side*w/2,top-0.034,z+side*depth/2,w-0.08,0.014,0.018,0x01ffdda1)
        end
    end
    wall(x,mid,back,w*2-0.04,h-0.018,0.1,wood)
    wall(x,mid,(turn+front)/2,0.1,h-0.024,front-turn-0.04,glass)
    box(x,mid-0.09,(turn+back)/2,w*2,0.18,turn-back,wood)
    box(x,mid+1.14,back+0.06,2.4,0.06,0.06,0x01ffe2bc)
end

function Stairs.build(box,wall)
    for n=0,1 do flight(box,wall,n) end
    wall(x-w/2,1.505,front+0.49,w,3.01,0.12,wood)
    for _,u in ipairs({x-w,x}) do wall(u,1.505,front+0.245,0.08,3.01,0.49,metal) end
    local roof,outer = Site.levels[2].y,Glass.solar(225)
    for side=-1,1,2 do
        local u = x+side*w
        shaft(box,wall,u,roof+1.12,front,back,2.24,metal,outer).channel = metal
    end
    wall(x,roof+1.12,back,w*2,2.24,0.1,outer).channel = metal
    wall(x+w/2,roof+1.12,front,w,2.24,0.1,wood)
    wall(x,roof+2.31,(front+back)/2,w*2+0.28,0.14,span+0.28,metal)
    box(x,roof+2.23,front-0.4,w*1.7,0.035,0.1,0x01ffe2bc)
end

function Stairs.rails(k)
    for n=0,1 do
        local y = Site.levels[n].y+0.94
        local h = Site.levels[n+1].y-Site.levels[n].y
        for side=-1,1,2 do
            local u = x+side*(w-0.1)
            k:rod(u,y+(side==1 and h/(2*Site.count) or h),front-depth/2,
                u,y+h/2,turn+depth/2,0.038,metal,20)
        end
    end
end

return Stairs
