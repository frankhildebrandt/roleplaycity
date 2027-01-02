local M = require("games.linden.scenery.materials")
local Shell = require("games.linden.klint.homes.studio.shell")
local Skin = require("games.linden.klint.homes.facade.skin")
local Tower = require("games.linden.klint.homes.studio.tower")
local signet = require("games.linden.klint.homes.studio.foghorn.signet")
-- Brick of the twenties on a base of limestone, bands of stone at every setback and green copper where the rain runs off.
local Facade = {}
local brick,burnt = M.exterior(M.brick)+0x7d5544,M.exterior(M.brick)+0x664236
local stone,shade = M.exterior(M.concrete)+0xcdbb98,M.exterior(M.concrete)+0xab9a7b
local patina,bronze = M.lacquer+0x6a9a86,M.lacquer+0x4a3424
local pavers,tar,dark,warm = M.pavers+0xb0a48d,M.asphalt+0x4a4742,M.iron+0x2c3132,0x01ffd59a
local door = M.glass+0x2f3a3c

local style = {door=door,painted={width=1.7,low=0.85,high=2.95}}

function style.wall(storey) return storey.low<4 and stone or storey.low>46 and burnt or brick end

-- Deep sashes under a flat arch of burnt brick, a stone sill below. High above the street their bars are flat.
function style.window(k,f,o,storey)
    if k.detail>1 then
        Skin.panel(k,f,o.from-0.1,o.to+0.1,o.low-0.14,o.low,stone,0.04)
        return
    end
    local tall,wide = o.high-o.low,o.to-o.from
    if storey.low>4 and storey.low<46 then
        Shell.bar(k,f,o.from-0.14,o.to+0.14,o.high,o.high+0.3,0.04,burnt)
        Shell.bar(k,f,(o.from+o.to)/2-0.12,(o.from+o.to)/2+0.12,o.high-0.02,o.high+0.36,0.08,stone,0.01)
        Shell.bar(k,f,o.from-0.14,o.to+0.14,o.low-0.15,o.low,0.14,stone)
    end
    local function bar(from,to,low,high,depth)
        if storey.low>8.5 then Skin.panel(k,f,from,to,low,high,bronze,depth) else Shell.bar(k,f,from,to,low,high,depth,bronze) end
    end
    for s=-1,1,2 do
        local x = (o.from+o.to)/2+s*(wide/2-0.04)
        bar(x-0.04,x+0.04,o.low,o.high,0.06)
    end
    bar(o.from,o.to,o.high-0.08,o.high,0.062)
    bar(o.from,o.to,o.low,o.low+0.08,0.062)
    bar(o.from,o.to,o.low+tall*0.62,o.low+tall*0.62+0.05,0.05)
    if k.detail==0 then
        local count = math.max(2,math.floor(wide/0.75+0.5))
        for i=1,count-1 do
            local x = o.from+i*wide/count
            bar(x-0.02,x+0.02,o.low,o.high,0.045)
        end
    end
end

-- Behind these bays the music stays inside: brick closes them, set back below the old arch.
function style.blind(k,f,o,storey)
    Skin.panel(k,f,o.from,o.to,o.low,o.high,storey.level==0 and shade or burnt)
    if k.detail>1 or storey.level==0 then return end
    Shell.bar(k,f,o.from-0.14,o.to+0.14,o.high,o.high+0.3,0.04,stone)
    Shell.bar(k,f,o.from-0.14,o.to+0.14,o.low-0.15,o.low,0.14,stone)
    for s=-1,1,2 do
        local x = s<0 and o.from or o.to
        Shell.bar(k,f,x-0.05,x+0.05,o.low,o.high,0.07,brick)
    end
end

-- Piers climb between the bays, a stone band marks the foot of each group of storeys.
function style.relief(k,b,storey,f)
    local m = storey.mass
    if storey.low<4 then
        Shell.bar(k,f,f.from,f.to,storey.high-0.62,storey.high-0.1,0.2,stone)
        if k.detail<2 then
            Shell.bar(k,f,f.from,f.to,storey.high-0.1,storey.high,0.32,stone)
            Shell.bar(k,f,f.from,f.to,-0.4,0.28,0.1,shade)
        end
        return
    end
    local crown,foot = storey.low>46,storey.low==m.low and k.detail<2 and 0.34 or 0
    for i=0,f.count do
        local x = f.from+i*f.gap
        local wide = (i==0 or i==f.count) and 0.42 or 0.3
        local from,to = math.max(f.from,x-wide/2),math.min(f.to,x+wide/2)
        Shell.bar(k,f,from,to,storey.low+foot,storey.high,crown and 0.12 or 0.16,crown and bronze or brick)
    end
    if foot>0 then Shell.bar(k,f,f.from,f.to,storey.low,storey.low+foot,0.24,stone) end
end

function style.roof(i) return i==3 and pavers or tar end

function style.parapet(k,f,m,i)
    local high = i==4 and 0.5 or i==3 and 1.05 or 0.8
    local metal = i>=3 and patina or stone
    Shell.bar(k,f,f.from,f.to,m.high-0.5,m.high+high,0.3,i==4 and bronze or brick,-0.2)
    Shell.bar(k,f,f.from-0.1,f.to+0.1,m.high+high,m.high+high+0.12,0.46,metal,-0.26)
    if k.detail>2 then return end
    Shell.bar(k,f,f.from-0.3,f.to+0.3,m.high-0.72,m.high-0.38,0.42,metal)
    if k.detail>1 then return end
    Shell.bar(k,f,f.from-0.12,f.to+0.12,m.high-0.95,m.high-0.72,0.24,stone)
    if i==1 or k.detail>0 then return end
    for j=0,f.count*2 do
        local x = f.from+j*f.gap/2
        Shell.bar(k,f,math.max(f.from,x-0.09),math.min(f.to,x+0.09),m.high-1.3,m.high-0.72,0.3,stone)
    end
end

local function entry(b)
    for _,d in ipairs(b.plans[0].doors) do if d.street then return d end end
end

-- A copper hood over the entrance with the name on its edge, two lanterns and the horn above.
local function entrance(k,b)
    local z,x = b.d/2,entry(b).x
    local e = k:at(x,0,z)
    for s=-1,1,2 do
        e:bevel(s*1.55,1.75,0.16,0.5,3.9,0.5,stone,0.06)
        e:bevel(s*1.55,0.25,0.18,0.62,0.5,0.62,shade,0.04)
        if k.detail<2 then
            e:bevel(s*1.55,2.35,0.5,0.2,0.46,0.2,bronze,0.03)
            e:box(s*1.55,2.35,0.5,0.15,0.34,0.21,warm)
        end
    end
    e:bevel(0,3.62,0.95,4.4,0.5,2.1,patina,0.14,0.12,true)
    e:box(0,3.36,0.95,4.1,0.03,1.9,bronze)
    if k.detail>1 then return end
    for i=-1,1 do e:box(i*1.1,3.335,0.95,0.5,0.02,0.5,warm) end
    for s=-1,1,2 do e:rod(s*1.7,3.85,1.8,s*1.7,5.2,0.1,0.03,dark,6) end
end

-- Empty shops keep their boards without a name.
local function boards(k,b)
    for i,d in ipairs(b.plans[0].doors) do
        if d.style=="street" then
            local e = k:at(d.x,0,b.d/2)
            e:box(0,2.72,0.05,1.2,0.34,0.1,bronze)
            if k.detail==0 then e:box(0,0.04,0.3,1.3,0.08,0.6,shade) end
        end
    end
end

-- Machine house, tank and a mast. They give the tower the height it always had.
local function crown(k,b)
    local y = b.h
    k:box(0.05,y+1.5,-1.05,15.1,3,2.9,brick)
    k:bevel(0.05,y+3.1,-1.05,15.5,0.3,3.3,patina,0.1)
    local t = k:at(11.6,y,-4.4)
    for a=-1,1,2 do for c=-1,1,2 do t:box(a*1.1,1.1,c*1.1,0.16,2.2,0.16,dark) end end
    t:box(0,2.2,0,2.7,0.14,2.7,dark)
    local sides = k.detail>1 and 8 or 18
    t:tube(0,2.27,0,0,5.1,0,1.5,1.5,sides,M.planks+0x6f5038)
    t:tube(0,5.1,0,0,6.1,0,1.62,0.08,sides,patina)
    if k.detail>1 then return end
    for i=0,3 do t:tube(0,2.6+i*0.72,0,0,2.66+i*0.72,0,1.53,1.53,sides,dark) end
    k:rod(-5.5,y+3.2,-1.05,-5.5,y+6.4,-1.05,0.05,dark,6)
    for i=1,3 do k:rod(-6.1,y+4+i*0.6,-1.05,-4.9,y+4+i*0.6,-1.05,0.02,dark,4) end
end

function Facade.draw(g,origin,b,detail)
    local k,first = Shell.frame(g,origin,b,detail),g:vertexCount()
    Shell.draw(k,b,style)
    crown(k,b)
    if detail>2 then return end
    entrance(k,b)
    if detail<2 then boards(k,b) end
    signet(k:at(-10.6,13.1,b.d/2+0.24),4.6,patina,detail<2)
    g:wallUV(first,k.x,k.y,k.z,b.w,b.d)
end

-- The name stands once, in three thin layers on the edge of the hood.
function Facade.label(fonts,b)
    local d = entry(b)
    for i=0,1 do
        local x,z = b:point(d.x,b.d/2+2.015+i*0.02)
        fonts.serif:sign("Foghorn Sound",x,b.y+3.63,z,0.42,b.yaw,i==1 and 0xf6e6c4 or 0x3b2015,0.05)
    end
    for _,s in ipairs(b.plans[0].doors) do
        if s.style=="street" then
            local x,z = b:point(s.x,b.d/2+0.11)
            fonts.bold:sign("For lease",x,b.y+2.72,z,0.15,b.yaw,0xf1e6cc,0.02)
        end
    end
end

return Facade
