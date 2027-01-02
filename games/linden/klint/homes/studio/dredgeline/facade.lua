local M = require("games.linden.scenery.materials")
local Shell = require("games.linden.klint.homes.studio.shell")
local Shops = require("games.linden.klint.houses.shops")
local Skin = require("games.linden.klint.homes.facade.skin")
local Tower = require("games.linden.klint.homes.studio.tower")
local signet = require("games.linden.klint.homes.studio.dredgeline.signet")
-- A frame of bare concrete filled with dark brick. Coral runs down the corner at the crossing, where the wall is painted.
local Facade = {middle=-10.73}
local raw,dark,slate = M.exterior(M.concrete)+0xaaaba5,M.exterior(M.concrete)+0x7c8081,M.exterior(M.brick)+0x565c60
local steel,coral,foam = M.iron+0x2a3034,M.exterior(M.plaster)+0xe06a4e,M.exterior(M.plaster)+0x7cc2b4
local ink,sand = M.exterior(M.plaster)+0x22313a,M.exterior(M.plaster)+0xe9d9b6
local gravel,deck,light = M.asphalt+0x55595a,M.concrete+0xa2a5a0,0x01ffdcb0

local style = {door=M.glass+0x27343a,painted={width=2.7,low=0.8,high=3.1}}

function style.wall(storey) return storey.low<5 and dark or storey.low>39 and raw or slate end

-- Wide steel windows with an opening light on one side.
function style.window(k,f,o,storey)
    if k.detail>1 then return end
    local function bar(from,to,low,high,depth)
        if storey.low>8 then Skin.panel(k,f,from,to,low,high,steel,depth) else Shell.bar(k,f,from,to,low,high,depth,steel) end
    end
    for s=0,1 do
        local x = s==0 and o.from or o.to-0.07
        bar(x,x+0.07,o.low,o.high,0.06)
        bar(o.from,o.to,s==0 and o.low or o.high-0.07,s==0 and o.low+0.07 or o.high,0.062)
    end
    local split = o.from+(o.to-o.from)*(storey.index%2==0 and 0.3 or 0.7)
    bar(split-0.03,split+0.03,o.low,o.high,0.05)
    if k.detail==0 then bar(o.from,o.to,o.high-0.75,o.high-0.7,0.05) end
    if storey.low>5 then Shell.bar(k,f,o.from-0.08,o.to+0.08,o.low-0.1,o.low,0.12,raw) end
end

-- The rooms for sound hide behind perforated steel in the same rhythm.
function style.blind(k,f,o,storey)
    Skin.panel(k,f,o.from,o.to,o.low,o.high,storey.level==0 and dark or ink)
    if k.detail>0 or storey.level==0 then return end
    for i=0,4 do
        local y = o.low+(i+0.5)*(o.high-o.low)/5
        Skin.panel(k,f,o.from+0.1,o.to-0.1,y-0.09,y+0.09,i==2 and foam or steel,0.05)
    end
end

-- Columns and edge beams of the frame.
function style.relief(k,b,storey,f)
    local low,high = storey.low,storey.high
    Shell.bar(k,f,f.from,f.to,high-0.42,high,0.14,raw)
    if k.detail>1 and storey.low>5 then return end
    for i=0,f.count,2 do
        local x = f.from+i*f.gap
        local from,to = math.max(f.from,x-0.3),math.min(f.to,x+0.3)
        Shell.bar(k,f,from,to,low<1 and -0.5 or low,high-0.42,0.2,i==f.count and f.name=="front" and coral or raw)
    end
end

function style.roof(i) return i>=3 and deck or gravel end

function style.parapet(k,f,m,i)
    local high = i==3 and 1.1 or 0.7
    Shell.bar(k,f,f.from,f.to,m.high-0.3,m.high+high,0.24,raw,-0.16)
    Shell.bar(k,f,f.from-0.05,f.to+0.05,m.high+high,m.high+high+0.06,0.34,steel,-0.21)
end

local function entry(b)
    for _,d in ipairs(b.plans[0].doors) do if d.street then return d end end
end

-- A deep steel box marks the entrance, coral inside. The name stands on its edge.
local function entrance(k,b)
    local e = k:at(entry(b).x,0,b.d/2)
    for s=-1,1,2 do
        e:box(s*1.75,1.95,0.7,0.16,3.9,1.4,steel)
        e:box(s*1.66,1.9,0.72,0.03,3.7,1.3,coral)
    end
    e:box(0,3.98,0.8,3.9,0.62,1.7,steel)
    e:box(0,3.66,0.78,3.3,0.03,1.5,coral)
    if k.detail>1 then return end
    for s=-1,1,2 do e:box(s*0.9,3.635,0.8,1.1,0.03,0.08,light) end
end

local function boards(k,b)
    for _,d in ipairs(b.plans[0].doors) do
        if d.style=="street" then
            local e = k:at(d.x,0,b.d/2)
            e:box(0,2.72,0.06,1.2,0.4,0.12,steel)
            for side=-1,1,2 do e:box(side*0.55,1.26,0.05,0.1,2.52,0.1,steel) end
            if k.detail==0 then e:box(0,0.04,0.3,1.3,0.08,0.6,dark) end
        end
    end
end

-- Bands of colour sweep between the columns of the blind wall at the crossing, like water behind a hull.
local function mural(k,b)
    local m = b.masses[1]
    local x,low,high = m.x2+0.06,0.25,4.7
    local from,to = m.z1+0.1,m.z2-0.1
    local tones = {ink,foam,sand,coral,ink}
    local count = k.detail==0 and 30 or 12
    local function edge(i,t) return low+(high-low)*(i/5+(i>0 and i<5 and 0.09*math.sin(t*9.4+i*1.3) or 0)) end
    for i=1,5 do
        for j=1,count do
            local a,c = (j-1)/count,j/count
            local z1,z2 = to-(to-from)*a,to-(to-from)*c
            local p,q,r,s = edge(i-1,a),edge(i-1,c),edge(i,c),edge(i,a)
            k:tri(x,p,z1,x,q,z2,x,r,z2,tones[i])
            k:tri(x,p,z1,x,r,z2,x,s,z1,tones[i])
        end
    end
end

-- Machine room, ducts and a lattice mast on the top roof.
local function crown(k,b)
    local y = b.h
    k:box(4.6,y+1.35,0.15,10.6,2.7,3.2,slate)
    k:box(4.6,y+2.78,0.15,10.9,0.16,3.5,raw)
    for i=0,2 do
        k:box(-2.6+i*2.3,y+0.6,-5.2,1.6,1.2,1.5,0x8f9695)
        if k.detail<2 then k:tube(-2.6+i*2.3,y+1.2,-5.2,-2.6+i*2.3,y+1.28,-5.2,0.55,0.55,14,steel) end
    end
    if k.detail>1 then return end
    k:rod(-2,y+0.5,-4.4,9.5,y+0.5,-3,0.22,0x9da3a2,8)
    for s=-1,1,2 do for t=-1,1,2 do k:rod(11.5+s*0.5,y,5+t*0.5,11.5+s*0.1,y+6.5,5+t*0.1,0.04,coral,4) end end
    for i=1,5 do
        local r = 0.5-0.066*i
        for s=-1,1,2 do
            k:rod(11.5-r,y+i*1.05,5+s*r,11.5+r,y+i*1.05,5+s*r,0.02,coral,4)
            k:rod(11.5+s*r,y+i*1.05,5-r,11.5+s*r,y+i*1.05,5+r,0.02,coral,4)
        end
    end
end

-- The grocer keeps the front that the street knows, moved to the left half of the house.
local function grocer(k,b)
    local front = k:at(Facade.middle,0,0)
    front.b,front.panel = k.b,k.panel
    Shops.draw(front,{shop=Shops.list[b.shop[1]][b.shop[2]],w=14.6,d=b.d})
end

function Facade.draw(g,origin,b,detail)
    local k,first = Shell.frame(g,origin,b,detail),g:vertexCount()
    Shell.draw(k,b,style)
    crown(k,b)
    if detail>2 then return end
    grocer(k,b)
    entrance(k,b)
    mural(k,b)
    if detail<2 then boards(k,b) end
    signet(k:at(12.516,11.4,b.d/2+0.08),2.3,coral,detail<2)
    g:wallUV(first,k.x,k.y,k.z,b.w,b.d)
end

function Facade.label(fonts,b)
    local x,z = b:point(entry(b).x,b.d/2+1.67)
    fonts.bold:sign("Dredgeline",x,b.y+3.98,z,0.42,b.yaw,0xffe3d2,0.05)
    local u,v = b:point(Facade.middle,0)
    Shops.label(fonts,{shop=Shops.list[b.shop[1]][b.shop[2]],facing=b.facing,y=b.y,d=b.d},u,v)
    for _,d in ipairs(b.plans[0].doors) do
        if d.style=="street" then
            x,z = b:point(d.x,b.d/2+0.13)
            fonts.bold:sign("For lease",x,b.y+2.75,z,0.15,b.yaw,0xe9ece6,0.02)
        end
    end
end

return Facade
