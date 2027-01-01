local M = require("games.linden.scenery.materials")
local Loft = require("games.linden.klint.clubs.ruby.loft")
local bench = require("games.linden.klint.clubs.ruby.bench")
local curtain = require("games.linden.klint.clubs.ruby.cloth")
local Lettering = require("games.linden.klint.clubs.lettering")
local Gallery = {}
local y = Loft.y
local boards,carpet = M.planks+0x6e4842,M.wear+0x4a141f
local brass,plum,dark = M.lacquer+0xb98a4a,M.planks+0x471920,M.lacquer+0x2a0f18
local clear,smoke = M.pane+0xfaf4f2,M.pane+0xf2ebea
local bulb = 0x01ffbb76
local public,private = M.velvet+0x8a1c30,M.velvet+0x3f1630
-- A round table stands where the legs of a bench leave room. The low ones belong to the benches along the walls.
local tables = {{5.45,-4.5},{5.45,-8.75},{5.45,-11.6},{-5.3,-2.2},{-3.4,-1.9}}
local stands = {{3.52,-8.75},{3.52,-11.25},{-4.36,-5.2}}
local bar = {x=-0.75,z=-0.56,w=1.7,d=0.5,h=0.94}
local posts = {{1.25,-3.02},{1.25,-4.38}}

function Gallery.furnish(site)
    for _,t in ipairs(tables) do
        site:place("klint_wohn_couchtisch",{x=t[1],z=t[2],lift=y})
        site:place("kneipe_windlicht",{x=t[1]+0.07,z=t[2]+0.06,lift=y+0.48})
        site:place("restaurant_glas",{x=t[1]-0.17,z=t[2]-0.16,lift=y+0.48})
    end
    for _,t in ipairs(stands) do site:place("kneipe_windlicht",{x=t[1],z=t[2],lift=y+0.62}) end
    site:row("restaurant_flasche",{x=-1.3,z=-0.5,count=3,dx=0.13,lift=y+bar.h})
    site:row("restaurant_glas",{x=-0.72,z=-0.48,count=4,dx=0.12,lift=y+bar.h})
    site:place("klint_wohn_tischlampe",{x=-0.1,z=-0.54,lift=y+bar.h})
    site:place("krankenhaus_gruenpflanze",{x=6.45,z=-3.2,lift=y})
    site:place("krankenhaus_gruenpflanze",{x=-6.5,z=-0.7,lift=y})
end

function Gallery.solids(solid)
    Loft.solids(solid)
    solid(bar.x,bar.z,bar.w,bar.d,bar.h,y)
    for _,t in ipairs(stands) do solid(t[1],t[2],0.36,0.36,0.62,y) end
    for _,p in ipairs(posts) do solid(p[1],p[2],0.2,0.2,1,y) end
end

-- Draw the slabs with their boards on top. The edge towards the hall carries a row of bulbs.
local function slabs(k)
    for _,f in ipairs(Loft.floors) do
        k:box((f[1]+f[2])/2,(y+Loft.under)/2,(f[3]+f[4])/2,f[2]-f[1],y-Loft.under,f[4]-f[3],boards)
    end
end

local function fascia(k,w)
    k:bevel(0,y-0.12,0.02,w,0.34,0.06,M.velvet+0x5c1626,0.02,0.014)
    for t=-1,1,2 do k:rod(-w/2,y-0.12+t*0.17,0.05,w/2,y-0.12+t*0.17,0.05,0.018,brass,6) end
    local n = math.floor(w/0.5)
    for i=1,n do k:ball(-w/2+(i-0.5)*w/n,y-0.12,0.06,0.036,bulb) end
end

-- Clear panes stand in a brass channel between slim posts.
local function balustrade(k,w)
    local n = math.max(1,math.floor(w/1.3+0.5))
    k:box(0,y+0.04,0,w,0.08,0.07,brass)
    k:rod(-w/2,y+1,0,w/2,y+1,0,0.026,brass,8)
    for i=0,n do k:post(-w/2+i*w/n,y,0,0.018,1,brass,nil,6) end
    for i=1,n do k:box(-w/2+(i-0.5)*w/n,y+0.5,0,w/n-0.07,0.8,0.012,clear) end
end

-- The lounge looks at the show through four tall panes.
local function front(k)
    local g,high = Loft.glass,Loft.top-y
    local n = 4
    for i=1,n do k:box(g.x-g.w/2+(i-0.5)*g.w/n,y+high/2,g.z,g.w/n-0.05,high-0.16,0.014,smoke) end
    for i=0,n do k:box(g.x-g.w/2+i*g.w/n,y+high/2,g.z,0.05,high,0.08,brass) end
    for _,h in ipairs({0.04,high-0.04}) do k:box(g.x,y+h,g.z,g.w,0.08,0.08,brass) end
end

local function stand(k,x,z)
    k:post(x,y,z,0.14,0.02,brass,nil,12)
    k:post(x,y+0.02,z,0.02,0.57,brass,nil,8)
    k:post(x,y+0.59,z,0.18,0.03,dark,nil,18)
end

-- Two rope posts and a small plate mark the way in. The curtain hangs on the lounge side.
local function entrance(k)
    for _,p in ipairs(posts) do
        k:post(p[1],y,p[2],0.1,0.02,brass,0.09,12)
        k:post(p[1],y+0.02,p[2],0.019,0.9,brass,nil,8)
        k:ball(p[1],y+0.95,p[2],0.04,brass)
        k:cord(0.02,M.velvet+0x8a1c30,{p[1],y+0.86,p[2], 1.07,y+0.66,p[2], 0.89,y+0.86,p[2]})
    end
    local plate = k:at(Loft.lounge+0.06,y+1.66,-4.66,90)
    plate:bevel(0,0,0.045,0.34,0.17,0.02,dark,0.02,0.006)
    Lettering.draw(plate:at(0,0,0.058),"VIP",0.09,brass)
    curtain(k:at(Loft.lounge-0.1,y,-3.7,-90),0.58,1)
end

local function cabinet(k)
    k:bevel(bar.x,y+bar.h/2,bar.z,bar.w-0.04,bar.h-0.04,bar.d-0.04,plum,0.02)
    k:bevel(bar.x,y+bar.h-0.02,bar.z,bar.w,0.04,bar.d,dark,0.02,0.01,true)
    for i=-1,1 do
        k:bevel(bar.x+i*0.55,y+0.46,bar.z-0.24,0.5,0.7,0.02,M.velvet+0x5c1626,0.02,0.012)
        k:ball(bar.x+i*0.55+0.19,y+0.5,bar.z-0.265,0.014,brass)
    end
end

-- Carpet leads from the stairs to the lounge and along the gallery.
function Gallery.draw(k)
    slabs(k)
    if k.detail>0 then return end
    fascia(k:at((Loft.west+Loft.void)/2,0,Loft.edge,180),Loft.void-Loft.west)
    fascia(k:at(Loft.void,0,(Loft.edge+Loft.back)/2,-90),Loft.edge-Loft.back)
    for _,r in ipairs(Loft.rails) do balustrade(k:at(r[1],0,r[2],r[4]),r[3]) end
    front(k)
    for _,b in ipairs(Loft.benches) do
        bench(k:at(b[1],y,b[2],b[3]),b[4],b[1]<Loft.lounge and private or public)
    end
    for _,t in ipairs(stands) do stand(k,unpack(t)) end
    entrance(k)
    cabinet(k)
    k:box(1.76,y+0.006,-3.2,1.1,0.012,5.4,carpet)
    k:box(4.95,y+0.006,-9.6,0.9,0.012,8.4,carpet)
    k:box(-3.1,y+0.006,-3.4,6.9,0.012,1.3,M.wear+0x35122a)
end

function Gallery.lights(lamp)
    lamp(-3.2,6.3,-2.9,6.6,0xffa266,1.15)
    lamp(5,6.3,-5.2,6,0xff9a62,0.95)
    lamp(4.9,6.3,-10.8,6.2,0xff8e60,1)
end

return Gallery
