local M = require("games.linden.scenery.materials")
local Axes = require("games.linden.klint.houses.industrial.axes")
local Bays = require("games.linden.klint.houses.industrial.bays")
local Masonry = require("games.linden.klint.houses.masonry")
local Industrial = {}
local iron, zinc = M.iron+0x303335, M.iron+0x716f65
local concrete = M.exterior(M.concrete)+0x72695b
local paint = M.palette(M.iron, {0x63372d,0x354a47,0x4f5656,0x7d492f,0x505040,0x343e49,0x644d34})
local uses = {
    mill = {"rolling mill", "boiler works", "cotton mill", "tool works", "machine shop", "wire mill"},
    quay = {"cold store", "bonded warehouse", "sail loft", "freight terminal", "grain store", "marine workshop"},
}
local fit = {
    ["rolling mill"]=Bays.gallery, ["boiler works"]=Bays.ducts, ["cotton mill"]=Bays.louvres,
    ["tool works"]=Bays.hoist, ["machine shop"]=Bays.dispatch, ["wire mill"]=Bays.coolers,
    ["cold store"]=Bays.coolers, ["bonded warehouse"]=Bays.hoist, ["sail loft"]=Bays.gallery,
    ["freight terminal"]=Bays.dispatch, ["grain store"]=Bays.louvres, ["marine workshop"]=Bays.ducts,
}

-- Only the two neighbouring works on the airport approach have enamel signs.
function Industrial.profile(b, seed)
    if b.style=="mill" and b.seed==7905 and b.w==32 then
        return {kind="rolling mill", brand="Twinroll",
            sign={x=0,y=3.8,z=b.d/2+1.635,height=0.43,color=0xe7b573}}
    elseif b.style=="quay" and b.seed==2976 and b.w==23 then
        return {kind="cold store", brand="Frostpin",
            sign={x=0,y=3.8,z=b.d/2+1.635,height=0.43,color=0xc1dbd5}}
    end
    local list = uses[b.style]
    return {kind=list[seed%#list+1]}
end

local function enamel(k, p, z)
    local cold = p.brand=="Frostpin"
    local ink = cold and 0xc1dbd5 or 0xe7b573
    k:box(0,3.8,z, 7.4,0.68,0.14, M.iron+(cold and 0x203c43 or 0x512c26))
    if cold then
        for i=-1,1 do
            local x = -3+i*0.17
            k:tri(x-0.078,4.01,z+0.09, x,3.53+math.abs(i)*0.16,z+0.09, x+0.078,4.01,z+0.09, ink)
        end
    else
        for s=-1,1,2 do
            local x = -3+s*0.22
            k:tube(x,3.8,z+0.06, x,3.8,z+0.1, 0.21,0.21,10,ink)
            k:tube(x,3.8,z+0.09, x,3.8,z+0.12, 0.096,0.096,8,iron)
        end
    end
end

-- Leave the full shutter clear and keep the patched end bays exposed.
local function loading(k, b, p, color)
    local z = b.d/2
    local style = math.floor(p.seed/11)%3
    local depth = p.brand and 1.53 or 0.5+style*0.69
    local width = p.brand and 7.36 or math.min(b.w-3, 6.72+math.floor(p.seed/37)%5*1.72)
    k:box(0,3.75,z+depth/2-0.06, width,0.21,depth+0.16, iron)
    if p.brand then
        enamel(k,p,z+depth)
    else
        k:box(0,3.77,z+depth, width+0.08,0.32,0.13, color)
    end
    for s=-1,1,2 do
        local x = s*3.06
        k:box(x,1.82,z+0.08, 0.34,3.64,0.52, style==0 and concrete or color)
        k:box(s*1.86,3.64,z+depth*0.61, 0.84,0.082,0.14, 0x01ffce8d)
        if k.detail==0 then
            k:box(x,0.535,z+0.15, 0.42,1.09,0.57, iron)
            k:box(x,3.51,z+0.21, 0.47,0.29,0.66, zinc)
            if depth>1 then
                k:tube(x,2.89,z+0.26, x,3.71,z+depth-0.16, 0.066,0.066,4,iron)
            end
        end
    end
    if k.detail>0 or style~=2 then return end
    for i=-2,2 do
        k:box(i*width/5,3.89,z+depth/2, 0.084,0.13,depth-0.17, zinc)
    end
end

-- A stepped parapet, projecting beams or a bolted truss across the blind ends.
local function structure(k, b, seed, color, step)
    local form = math.floor(seed/53)%3
    local w, z = b.w, b.d/2
    if form==0 then
        local brick = M.salt+(seed%5<2 and 0x55382e or 0x723f32)
        for i=1,3 do
            local width = w*(1.09-i*0.21)
            local y = b.h-0.22+i*0.37
            k:box(0,y,z-0.12, width,0.35,0.58, brick)
            k:box(0,y+0.19,z-0.12, width+0.23,0.096,0.71, concrete)
        end
    elseif form==1 then
        for y=4.12+step,math.min(b.h-1,21),step*2 do
            k:box(0,y,-z-0.08, w+0.48,0.28,0.44, iron)
            for s=-1,1,2 do
                k:box(s*(w/2+0.09),y,0, 0.49,0.32,b.d+0.32, color)
                if k.detail==0 then
                    k:box(s*(w/2+0.15),y+0.16,0, 0.58,0.075,b.d+0.43, zinc)
                end
            end
        end
    else
        local n = 2*math.max(1,math.floor(b.d/4.5))
        local span = (b.d-1.6)/n
        for s=-1,1,2 do
            local x = s*(w/2+0.23)
            for t=-1,1,2 do k:box(x,4.86+t*0.65,0, 0.64,0.16,b.d-1.4, color) end
            if k.detail==0 then
                for i=1,n do
                    local u = (i-(n+1)/2)*span
                    k:tube(x,4.86+(-1)^i*0.65,u-span/2, x,4.86-(-1)^i*0.65,u+span/2, 0.1,0.1,4,iron)
                end
            end
        end
    end
end

-- Match windows.lua so equipment replaces complete bays even on narrow infill.
function Industrial.draw(k, b, p)
    local mill = b.style=="mill"
    local floors = math.max(1,math.floor((b.h-4.51)/(mill and 4 or 3.2)+0.5))
    local step = (b.h-4.51)/floors
    local plain = math.max(2,math.floor((b.w-0.24)/(mill and 4 or 2.85)))
    local front = Axes(b,Masonry.scheme(b).works.front,{floors=floors,step=step,count=plain,gap=(b.w-0.24)/plain})
    local count,gap = front.count,front.gap
    local draw = fit[p.kind]
    local bays = draw==Bays.hoist and 1 or math.min(count-1,1+math.floor(p.seed/7)%3)
    local offset = math.floor(p.seed/83)%(count-bays+1)
    local x = (offset-(count-bays)/2)*gap
    local levels = math.min(floors,1+math.floor(p.seed/23)%3)
    local color = paint[math.floor(p.seed/17)%#paint+1]
    loading(k,b,p,color)
    structure(k,b,p.seed,color,step)
    draw(k,x,b.d/2,bays*gap-0.44,step,levels,color)
end

return Industrial
