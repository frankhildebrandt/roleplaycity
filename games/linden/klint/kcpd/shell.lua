local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Site = require("games.linden.klint.kcpd.site")
local Steps = require("games.linden.klint.kcpd.steps")
local Facade = require("games.linden.klint.kcpd.facade")
local Shell = {}
local Stairs = require("games.linden.klint.kcpd.stairs")
local stone,navy,gold = M.concrete+0xb6aea0,0x182d3e,0xb59961
local window,iron,light = M.pane+0xe1ecf0,M.iron+0x293740,0x18ffe3b9
local smoked, mist = require("games.linden.klint.kcpd.lobby.fittings").smoked, M.pane+0xbccbd1
local obsidian = M.glass+0x101920
local brick,concrete,burnt = M.exterior(M.brick)+0x5d473b,M.exterior(M.concrete)+0xa39b8c,M.exterior(M.brick)+0x4a372e
local cut = Site.setback
local storeys = {0,1,2,5,6}
local deck = M.concrete+0x99978c
local finish,ceiling = 0.07,0.05
-- Position and relative length of the panels below the canopy. Each one carries a single light at its middle,
-- with the same power per metre. Three lights leave room in the lamp lists of the pavement.
local canopy = {{-3,2},{0,1},{3,2}}

-- The two galleries wrap around the inset command floor, with exits to both ends.
local function edge(b,x,z,w,d)
    b:solid(x,0.64,z,w,1.28,d)
    b:box(x,0.15,z,w,0.30,d,stone)
    b:box(x,0.74,z,w,0.88,d,window)
    b:box(x,1.22,z,w,0.08,d,iron)
    local n = math.ceil(math.max(w,d)/2)
    for i=0,n do
        local t = i/n-0.5
        b:box(x+t*w,0.71,z+t*d,0.09,1.04,0.09,iron)
    end
end

local function terrace(b)
    for s=-1,1,2 do
        edge(b,s*17.82,25,0.074,49.64)
        edge(b,0,25+s*24.82,35.64,0.074)
        for _,z in ipairs({2,14,34,48}) do
            b:wall(s*16.95,0.34,z,1.12,0.68,1.14,navy)
            b:box(s*16.95,0.66,z,1.14,0.054,1.16,gold)
            b:prop("krankenhaus_gruenpflanze",s*16.95,z,0,0.67)
        end
        for _,z in ipairs({1,49}) do
            b:box(s*7,0.245,z-0.296,3.36,0.052,0.028,light)
            b:lamp(s*7,0.78,z,5.2,0xffdbaf,0.86)
            b:wall(s*7,0.22,z,3.8,0.44,0.57,iron)
            for i=-2,2 do b:box(s*7,0.46,z+i*0.123,3.88,0.078,0.111,M.planks+0x865638) end
        end
    end
end

function Shell.build(b,n)
    local w,d = n>=2 and 14 or 18,n>=2 and 21 or 25
    local trim = n==3 and cut or 0
    local h = n==3 and 1.06 or 4.25
    local function section(x,z,width,depth)
        b:solid(x,h/2,z,width,h,depth)
    end
    for s=-1,1,2 do
        if n==0 and s==1 then
            section(w,14.4,0.22,28.8)
            section(w,40.6,0.22,18.8)
        else section(s*w,25-trim/2,0.22,2*d-trim) end
        local front = n==0 and s==-1
        local z = front and Steps.door or 25+s*d
        if n==6 and s==1 then
            for t=-1,1,2 do
                b:door(t*7,46-cut,2,0,"steel").tint = mist
                section(t*11,46-cut,6,0.22)
            end
            section(0,46-cut,12,0.22)
        elseif n==2 or front then
            local gap = n==2 and 2.4 or 3.2
            for t=-1,1,2 do section(t*(w+gap/2)/2,z,w-gap/2,0.22) end
            b:door(0,z,gap,0,n==0 and "entry" or "steel").tint = front and smoked or mist
        else section(0,z-(s==1 and trim or 0),2*w,0.22) end
    end
    if n>0 then
        local inset = n>=3
        Stairs.slab(function(...) b:solid(...) end,0,-0.125,25-trim/2,inset and 28 or 36,0.25,inset and 42-trim or 50)
    end
    if n==0 then
        Steps.build(b)
        Facade.build(b)
        for side=-1,1,2 do
            b:wall(side*11.85,-0.39,0.87,12.3,1.23,1.74,stone)
            for i=0,2 do
                local x = side*(6+i*5.82)
                if i>0 then b:box(x,2.1,0,0.5,4.2,0.48,stone) end
                b:lamp(x,2.2,-0.94,5.5,0xffe6bd,0.98)
                if i<2 then
                    b:box(x+side*2.91,0.24,0.86,5.23,0.12,1.37,M.soil+0x423e32)
                    for j=1,3 do b:prop("krankenhaus_gruenpflanze",x+side*(1.44*j),0.86,0,0.29) end
                end
            end
        end
        b:lamp(0,6.65,-2.14,5.5,0xffdb9c,1.7)
        b:light(0,2.95,6.23,7,0xffedda,0.95)
        b:sign("KLINT CITY POLICE DEPARTMENT",0,3.81,-2.14,0.337,180,0xffe6bc)
        for _,p in ipairs(canopy) do b:lamp(p[1],3.12,-1.02,4,0xffdfac,0.73*p[2]) end
    elseif n==2 then terrace(b)
    elseif n==6 then require("games.linden.klint.kcpd.skydeck")(b,edge)
    elseif n==3 then
        for s=-1,1,2 do
            edge(b,s*13.9,25-trim/2,0.085,41.8-trim)
            edge(b,0,25-trim/2+s*(20.9-trim/2),27.8,0.085)
        end
        for _,x in ipairs({-12,12}) do
            for _,z in ipairs({6,21,37}) do
                b:post(x,0,z,0.2,0.89,iron)
                b:post(x,0.89,z,0.21,0.13,light)
                b:post(x,1.02,z,0.26,0.055,navy)
                b:solid(x,0.54,z,0.22,1.08,0.22)
                b:lamp(x,1.36,z,7.8,0xffe6bf,1.38)
            end
        end
        for _,z in ipairs({11,37}) do b:lamp(0,2.8,z,10,0xc3e6ee,0.96) end
        b:sign("K C P D",0,-0.6,2.79,0.84,180,0xffe6bc)
        b:sign("ROOF   /   KCPD",0,2.38,24.09,0.219,0)
    end
end

-- Painted lining on the room side of the piers and sills. The stone outside stays as it is. At a corner of the house the
-- lining ends in the next wall, whose corner lies at left or right.
local function lining(k,a,c,sill,n,pitch,left,right)
    local function sleeve(x,half,y,z,h,d,color)
        local from,to = math.max(x-half,left),math.min(x+half,right)
        k:box((from+to)/2,y,z,to-from,h,d,color)
    end
    local x,w = (a+c)/2,c-a
    k:box(x,sill/2,-0.123,w,sill,0.02,0xdbd6c9)
    k:box(x,0.088,-0.138,w,0.176,0.02,navy)
    k:box(x,3.985,-0.15,w,0.47,0.02,0xdbd6c9)
    for i=0,n do
        sleeve(a+i*pitch,0.186,2.1,-0.132,4.2,0.24,0xdbd6c9)
        sleeve(a+i*pitch,0.194,0.088,-0.134,0.176,0.256,navy)
    end
end

-- Construct each bay around the glass. The main entry and intake are cut out of the bay grid.
local function bays(k,a,c,sill,left,right)
    local n = math.ceil((c-a)/4.3)
    local pitch = (c-a)/n
    local lower = k.y < Site.heights[2]
    local barred = k.y == Site.heights[0] and k.detail<2 and math.abs(k.s)>0.5
    k:box((a+c)/2,sill/2,0,c-a,sill,0.23,brick)
    k:box((a+c)/2,4.01,0,c-a,0.52,0.28,concrete)
    k:box((a+c)/2,4.01,0.158,c-a,0.49,0.029,brick)
    if sill<1 then k:box((a+c)/2,0.31,0.14,c-a,0.54,0.045,burnt) end
    if k.detail>1 then
        k:box((a+c)/2,(sill+3.75)/2,0,c-a,3.75-sill,0.09,M.glass+(lower and 0x30414a or 0x52636c))
    end
    if k.detail<=1 then lining(k,a,c,sill,n,pitch,left,right) end
    for i=0,n do
        local x = a+i*pitch
        k:box(x,2.14,0,0.36,4.28,0.48,brick)
        k:box(x,2.1,0.24,0.15,3.91,0.075,iron)
        if i<n and k.detail<=1 then
            x = x+pitch/2
            k:box(x,(sill+3.75)/2,0,pitch-0.36,3.75-sill,0.031,lower and smoked or mist)
            k:box(x,sill,0,pitch-0.28,0.12,0.45,iron)
            k:box(x,3.21,0,pitch-0.36,0.085,0.18,navy)
            k:box(x,3.72,0,pitch-0.36,0.12,0.18,iron)
            if barred then Facade.grille(k,x,sill,3.75,pitch-0.36) end
            for t=-1,1 do
                k:box(x+t*(pitch-0.4)/2,(sill+3.75)/2,0,0.081,3.75-sill,0.17,navy)
            end
        end
    end
end

-- A door at x divides the glass of a wall into two runs. Each run also learns where the whole wall ends.
local function runs(k,a,c,x,gap,high,visit)
    local sill = high and 2.71 or 0.62
    if not x then return visit(k,a,c,sill,a,c) end
    visit(k,a,x-gap/2-0.18,sill,a,c)
    visit(k,x+gap/2+0.18,c,sill,a,c)
end

local function face(k,a,c,x,gap,high)
    runs(k,a,c,x,gap,high,bays)
    if not x then return end
    k:box(x,3.36,0,gap+0.02,1.8,0.24,navy)
    k:box(x,3.38,0.139,gap,1.72,0.03,obsidian)
end

-- The diffuser stands 15 mm proud of its iron tray. The tray is recessed into the soffit.
local function panel(k,x,length)
    k:box(x,3.39,-1.05,length,0.04,0.22,light)
    if k.detail<=1 then k:box(x,3.405,-1.05,length+0.08,0.04,0.3,iron) end
end

local function entrance(k)
    k:box(0,3.95,-1.01,12.4,1.08,2.2,navy)
    for _,y in ipairs({3.48,4.41}) do k:box(0,y,-1.03,12.46,0.054,2.23,gold) end
    for _,p in ipairs(canopy) do panel(k,p[1],1.42*p[2]) end
    for s=-1,1,2 do
        k:box(s*1.74,1.77,Steps.door-0.19,0.24,3.54,0.18,navy)
        k:box(s*1.74,1.77,Steps.door-0.293,0.068,3.54,0.045,gold)
        k:box(s*5.98,1.69,-0.24,0.51,3.38,0.45,stone)
        k:box(s*5.98,1.97,-0.51,0.31,1.54,0.15,navy)
        k:box(s*5.98,1.97,-0.61,0.18,1.41,0.055,light)
    end
    k:box(0,6.54,-0.29,3.16,4.17,0.2,obsidian)
    for s=-1,1,2 do
        local x,y = 0,7.88
        for _,p in ipairs({{1.15,7.65},{1.15,6.39},{0.92,5.86},{0,5.15}}) do
            k:rod(x,y,-0.448,s*p[1],p[2],-0.448,0.055,gold,10)
            k:ball(s*p[1],p[2],-0.448,0.055,gold)
            x,y = s*p[1],p[2]
        end
    end
    -- Faceted star in relief outside, with a matching flush inlay inside.
    for i=0,9 do
        local a,b = i*math.pi/5,(i+1)*math.pi/5
        local r,t = i%2==0 and 0.96 or 0.43,i%2==1 and 0.96 or 0.43
        local x,y,u,v = r*math.sin(a),r*math.cos(a),t*math.sin(b),t*math.cos(b)
        local bronze = i%2==0 and 0xf2ce84 or gold
        k:tri(0,6.59,-0.69,x,6.59+y,-0.51,u,6.59+v,-0.51,bronze)
        k:tri(0,0.014,7,1.42*x,0.014,7+1.42*y,1.42*u,0.014,7+1.42*v,bronze)
    end
end

local function size(n)
    return n>=2 and 14 or 18,n>=2 and 21 or 25,n==0 and Steps.door or 0,n==6 and cut or 0
end

-- Visit the outer walls of a storey with the place and width of their doors. Local +Z looks out.
local function walls(f,n,visit)
    local w,d,inset,trim = size(n)
    visit(f:at(0,0,-d+inset,180),-w,w,(n==0 or n==2) and 0,n==0 and 3.2 or 2.4)
    local rear = f:at(0,0,d-trim)
    if n==6 then
        visit(rear,-w,0,-7,2)
        visit(rear,0,w,7,2)
    else visit(rear,-w,w,n==2 and 0,2.4,n==0) end
    visit(f:at(w,0,0,90),-d+trim,d,n==0 and -5,2.4)
    visit(f:at(-w,0,0,-90),-d,d-trim)
end

-- List the runs of glass in the world, for the lights of the house from afar.
function Shell.glass()
    local list = {}
    local function add(k,a,c,sill)
        local p = k:at((a+c)/2,(sill+3.75)/2,0)
        list[#list+1] = {x=p.x,y=p.y,z=p.z,yaw=p.yaw,w=c-a,h=3.75-sill}
    end
    local k = Frame.new(nil,{x=0,z=0},Site)
    for _,n in ipairs(storeys) do
        walls(k:at(0,Site.heights[n],25),n,function(f,a,c,x,gap,high) runs(f,a,c,x,gap,high,add) end)
    end
    return list
end

function Shell.draw(k)
    for _,n in ipairs(storeys) do
        local w,d,inset,trim = size(n)
        local f = k:at(0,Site.heights[n],25)
        local function plate(x,y,z,width,height,depth,color)
            f:box(x,y,z-25,width,height,depth,color)
        end
        if n==0 then
            local base = Site.heights[0]+0.004
            Stairs.slab(plate,0,-base/2,25+inset/2,36.16,base,50-inset,deck)
        else
            local rim = n==2 and 4 or 0
            Stairs.slab(plate,0,-finish/2,25,2*(w+rim)+0.16,finish,2*(d+rim)+0.16,deck)
        end
        -- Stack ceiling, fascia and floor finish edge to edge around the stair opening.
        local top = Site.heights[Site.above[n]]-Site.heights[n]-finish
        local bottom = 4.25+ceiling/2
        Stairs.slab(plate,0,(bottom+top)/2,25-trim/2,w*2+0.67,top-bottom,d*2+0.67-trim,concrete)
        Stairs.slab(plate,0,4.25,25-trim/2,w*2+0.72,ceiling,d*2+0.72-trim,0xded7c7)
        walls(f,n,face)
        if k.detail<=1 then
            for i=-w+2,w-1,2 do
                if math.abs(i)>2 then f:box(i,0.001,inset/2,0.013,0.002,2*d-inset,0x666762) end
            end
            for i=-d+2,d-1,2 do
                if i+25<Site.start or i+25>Site.back then f:box(0,0.001,i,2*w,0.002,0.013,0x666762) end
            end
        end
    end
    Steps.draw(k)
    Facade.draw(k)
    entrance(k:at(0,Site.heights[0],0))
    Stairs.slab(function(...) k:box(...) end,0,Site.heights[3]-finish/2,25-cut/2,28.22,finish,42.22-cut,0x484f50)
    local roof = k:at(0,Site.heights[3],11.95)
    roof:post(0,0,0,7.32,0.035,0x354849,nil,64)
    for j=0,63 do
        local angle = j*360/64
        local p = roof:at(0,0,0,angle)
        p:box(0,0.044,6.37,0.646,0.018,0.32,0xf2bc59)
        if j%4==0 then p:post(0,0.035,7.05,0.11,0.075,0x188affe1) end
    end
    for s=-1,1,2 do roof:box(2*s,0.05,0,0.95,0.026,7.34,0xeeeee5) end
    roof:box(0,0.05,0,3.1,0.026,1.05,0xeeeee5)
end

return Shell
