local Kit = require("games.linden.scenery.buildings.kit")
local Frame = require("games.linden.scenery.city.frame")
local Pictures = require("games.linden.klint.homes.pictures")
local Skin = require("games.linden.klint.homes.facade.skin")
local Tower = require("games.linden.klint.homes.studio.tower")
local Windows = require("games.linden.klint.window_rooms")
-- The outer walls of a studio tower, block by block and storey by storey. Rooms bring their real windows, storeys without
-- tenants show painted ones. The style of each house adds its relief, its crown and its entrance.
local Shell = {}
local offices = Windows.plan({style="finance"})

-- Every storey from the street to the roof as the height of its floor and of the next one.
function Shell.storeys(b)
    if b.outside then return b.outside end
    local list,a = {},b.ascent
    for n=0,b.top do list[#list+1] = {low=b.heights[n],level=n} end
    for _,free in ipairs(a.free) do list[#list+1] = {low=free.far and a.far[free.level] or a.near[free.level]} end
    table.sort(list,function(p,q) return p.low<q.low end)
    for i,s in ipairs(list) do
        s.index,s.high = i,list[i+1] and list[i+1].low or b.h
        for _,m in ipairs(b.masses) do if s.low>=m.low-0.01 and s.low<m.high-0.01 then s.mass = m end end
    end
    b.outside = list
    return list
end

-- A bar that stands out from a wall by its depth, in the heights and along the line of that wall.
function Shell.bar(k,f,from,to,low,high,depth,color,out)
    local across = f.at+f.out*((out or 0)+depth/2)
    if f.upright then k:box(across,(low+high)/2,(from+to)/2,depth,high-low,to-from,color)
    else k:box((from+to)/2,(low+high)/2,across,to-from,high-low,depth,color) end
end

local function painted(b,storey,f,window)
    local list = {}
    for i=1,f.count do
        local at,half = Tower.bay(f,i),math.min(window.width,f.gap-0.5)/2
        list[i] = {from=at-half,to=at+half,low=storey.low+window.low,high=storey.low+window.high,free=true,
            key=b.seed*7+storey.index*31+i*5+#f.name*11}
    end
    return list
end

-- Real openings of the rooms, and the bays between them that were bricked up long ago.
local function real(b,storey,f,style)
    local list,window = Skin.holes(b,storey.level,f,true),b.site.windows[storey.level]
    if not window or not style.blind then return list end
    for i=1,f.count do
        local at,half = Tower.bay(f,i),math.min(window.width,f.gap-0.5)/2
        local taken = false
        for _,o in ipairs(list) do taken = taken or o.from<at+half+0.1 and o.to>at-half-0.1 end
        if not taken then
            list[#list+1] = {from=at-half,to=at+half,low=storey.low+window.low,high=storey.low+window.high,blind=true}
        end
    end
    table.sort(list,function(p,q) return p.from<q.from end)
    return list
end

local function pane(k,b,storey,f,o,style)
    if o.door then
        if k.detail>1 or o.door.style~="lobby" and o.door.style~="street" and o.door.style~="terrace" then
            Skin.panel(k,f,o.from,o.to,o.low,o.high,style.door)
        end
        return
    end
    local bright = storey.level and (storey.level==0 or b.site.bright and b.site.bright[storey.level])
    if o.blind then return style.blind(k,f,o,storey) end
    if not bright or k.detail>1 then
        Skin.panel(k,f,o.from,o.to,o.low,o.high,o.free and Windows.tint(offices,o.key) or Pictures.tint(b,storey.level,o.space))
    end
    if k.detail<3 then style.window(k,f,o,storey) end
end

local function band(k,b,storey,f,style)
    local wall = style.wall(storey,f)
    local low,high = storey.index==1 and -0.5 or storey.low,storey.high
    local holes = storey.level and real(b,storey,f,style) or painted(b,storey,f,style.painted)
    local at = f.from
    for _,o in ipairs(holes) do
        Skin.panel(k,f,at,o.from,low,high,wall)
        Skin.panel(k,f,o.from,o.to,low,o.low,wall)
        Skin.panel(k,f,o.from,o.to,o.high,high,wall)
        pane(k,b,storey,f,o,style)
        at = o.to
    end
    Skin.panel(k,f,at,f.to,low,high,wall)
end

-- The part of a roof that the block above leaves free, as up to four rectangles.
function Shell.ring(m,inner,put)
    if not inner then return put(m.x1,m.x2,m.z1,m.z2) end
    for _,r in ipairs({{m.x1,m.x2,inner.z2,m.z2},{m.x1,m.x2,m.z1,inner.z1},{m.x1,inner.x1,inner.z1,inner.z2},{inner.x2,m.x2,inner.z1,inner.z2}}) do
        if r[2]-r[1]>0.05 and r[4]-r[3]>0.05 then put(r[1],r[2],r[3],r[4]) end
    end
end

-- The slab of a roof ends just behind the outer walls.
local function slab(k,m,x1,x2,z1,z2,color)
    x1,x2,z1,z2 = math.max(x1,m.x1+0.005),math.min(x2,m.x2-0.005),math.max(z1,m.z1+0.005),math.min(z2,m.z2-0.005)
    k:box((x1+x2)/2,m.high-0.16,(z1+z2)/2,x2-x1,0.32,z2-z1,color)
end

local function roofs(k,b,style)
    for i,m in ipairs(b.masses) do
        local inner = b.masses[i+1]
        Shell.ring(m,inner,function(x1,x2,z1,z2)
            slab(k,m,x1,x2,z1,z2,style.roof(i))
        end)
        local flush = {front=inner and inner.z2==m.z2,rear=inner and inner.z1==m.z1,left=inner and inner.x1==m.x1,right=inner and inner.x2==m.x2}
        for _,f in ipairs(Tower.faces(m,b.site.gap)) do
            if not flush[f.name] then style.parapet(k,f,m,i) end
        end
    end
end

function Shell.frame(g,origin,b,detail)
    local k = Frame.new(g,origin,b,detail)
    k.b,k.panel = {kind="block",seed=b.seed},Kit.panel
    if detail==0 then k.furniture = origin.furniture end
    return k
end

function Shell.draw(k,b,style)
    for _,storey in ipairs(Shell.storeys(b)) do
        for _,f in ipairs(Tower.faces(storey.mass,b.site.gap)) do
            band(k,b,storey,f,style)
            if k.detail<3 and style.relief then style.relief(k,b,storey,f) end
        end
    end
    roofs(k,b,style)
end

-- Somebody at the street or on a neighbouring roof meets the walls of every block above the ground floor.
function Shell.envelope(b,put)
    for i,m in ipairs(b.masses) do
        local low,h = math.max(m.low,b.heights[1]),m.high-math.max(m.low,b.heights[1])
        if h>0 then
            for s=0,1 do
                put((m.x1+m.x2)/2,s==0 and m.z1+0.12 or m.z2-0.12,m.x2-m.x1,0.24,low,h)
                put(s==0 and m.x1+0.12 or m.x2-0.12,(m.z1+m.z2)/2,0.24,m.z2-m.z1,low,h)
            end
        end
    end
end

return Shell
