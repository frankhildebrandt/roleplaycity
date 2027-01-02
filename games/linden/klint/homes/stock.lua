local Bays = require("games.linden.klint.houses.bays")
local Building = require("games.linden.klint.homes.building")
local decor = require("games.linden.klint.homes.villa.decor")
local salon = require("games.linden.klint.homes.residence.decor")
local lobby = require("games.linden.klint.homes.hotel.lobby")
local Buckets = require("engine.world.buckets")
local Tower = require("games.linden.klint.homes.studio.tower")
local Villa = require("games.linden.klint.homes.villa")
local Stock = {level=0.02}
local sites = {"slate","cinder","ashbank","lofts","uptown","edges","breakers","villas","gateway","studios"}
local shell,cap = 0.12,0.39
-- Wide window bays give rooms in which the camera stays behind the figure. Halls and corridors grow with them.
local slim,wide = {corridor=1.7,strip=1.3},{corridor=2.2,strip=1.6,rhythm=4.2}
local lists,near = {},Buckets.new(48)

-- The top floor keeps its stair and its shafts. Everything else becomes open deck.
local function deck(rows)
    local function open(row)
        return (row:gsub("(%u)(%d+)%l?",function(kind,bays)
            return (kind=="S" and "S" or kind=="E" and "X" or "T")..bays
        end))
    end
    return {front=open(rows[1]),rear=open(rows[2]),open=true}
end

-- Ground floor, repeating upper floors, roof and cellar become one list of storeys.
local function storeys(p)
    local list = {[0]={front=p.ground and p.ground[1],rear=p.ground and p.ground[2],hall=p.hall,void=p.above}}
    for n=1,p.floors do
        local rows = p.upper and p.upper[(n-1)%#p.upper+1] or {}
        if n==p.floors and p.penthouse then rows = p.penthouse end
        list[n] = {front=rows[1],rear=rows[2],layout=p.suite and "residence"}
    end
    if p.roof then list[p.floors+1] = deck({list[p.floors].front,list[p.floors].rear}) end
    if not p.served then
        for n=0,#list-1 do list[n].upper = n+1 end
    end
    if p.cellar then
        assert(not p.roof)
        list[p.floors+1] = {front=p.cellar[1],rear=p.cellar[2],upper=0,below=true}
    end
    return list
end

-- A modern front has panes of its own size. The same panes run through to the lobby on the ground floor.
local function glaze(p,b)
    b.glazed,b.near,b.decor = p.glazed,26,lobby
    b.hallway = p.base or 4.12
    for _,bays in ipairs({b.bays,b.sides}) do bays.width,bays.height = bays.gap*p.glazed[1],p.glazed[2] end
    b.pavement = {floor=0,low=0.24,high=3.3}
end

-- A block shares its window rhythm with the street wall of its style.
local function block(p,b)
    local base,step = p.base or 4.12,b.style=="loft" and 4 or 3.2
    local count = p.storeys or p.floors
    b.h = base+count*step+cap
    b.front,b.pitch = (b.d-b.corridor)/2,step
    local wall = {style=b.style,seed=b.seed,h=b.h,rhythm=b.rhythm}
    b.bays = Bays(wall,b.w,count*step)
    b.sides = Bays(wall,b.d,count*step)
    if p.glazed then glaze(p,b) end
    b.gap = b.bays.gap
    b.heights = {[0]=p.raised or 0}
    for n=1,p.floors do b.heights[n] = base+((p.served and p.served[n] or n)-1)*step end
    if p.roof then b.heights[p.floors+1] = base+count*step+cap end
    if p.cellar then b.heights[p.floors+1] = p.raised-2.72 end
    function b.window(n)
        if n==0 then return b.pavement end
        local low = b.heights[n]
        if low<0 then return {floor=-1,low=0.14,high=0.62} end
        if n>p.floors then return false end
        local middle,half = low+step/2,b.bays.height/2
        return {floor=p.served and p.served[n] or n,low=middle-half,high=middle+half}
    end
    if p.hall then b.hall = p.hall[2]*b.gap end
    if p.served then
        b.names = {[0]="1"}
        for n,floor in ipairs(p.served) do b.names[n] = tostring(floor+1) end
    elseif p.cellar then
        b.names = {[p.floors+1]="S"}
    end
end

-- Galleries, cottages and mobile homes derive their windows from the rooms.
local function detached(p,b)
    local step = b.layout=="gallery" and 2.9 or 2.85
    b.gap,b.pitch = p.bays and b.w/p.bays,step
    b.h,b.heights = (p.floors+1)*step,{}
    for n=0,p.floors do b.heights[n] = (p.layout=="trailer" and 0.52 or 0)+n*step end
end

local function owner(address)
    for _,host in ipairs(require("games.linden.klint.oldtown").houses) do
        if host.address==address then return host end
    end
    error("No house at "..address)
end

-- An existing apartment house of The Breakers gives its glass line, its floors and its terraces.
-- The rooms behind the lift keep their depth. A deeper house gives the rest to the living room.
local function resident(p,b)
    local host = owner(p.address)
    b.host,host.residents = host,b
    local front,rear = host.d/2-1.94,-host.d/2+0.31
    local middle,step = (front+rear)/2,host.h/host.floors
    b.w,b.d = host.w-0.62,front-rear
    b.x,b.z = host.x+middle*host.sin,host.z+middle*host.cos
    b.y,b.cos,b.sin,b.yaw = host.y+0.115,host.cos,host.sin,math.atan2(host.sin,host.cos)
    b.porch,b.terrace,b.slab,b.h = 1.35,1.7,0.42,host.h
    function b.terraces(n)
        local span = b.w-0.32
        if host.variant~=2 then return -span/2,span/2 end
        local wing,side = b.w*0.41,(n+1+host.seed)%2==0 and 1 or -1
        return -side*wing/2-(span-wing)/2,-side*wing/2+(span-wing)/2
    end
    b.front,b.pitch,b.style = b.d-b.corridor-6.95,step,"villa"
    b.decor = salon
    p.floors = host.floors-2
    local count = math.floor(b.w/2.25)
    local gap = b.w/count
    b.gap,b.bays = gap,{count=count,gap=gap,width=gap-0.095}
    count = math.floor(b.d/2.25)
    b.sides = {count=count,gap=b.d/count,width=b.d/count-0.095}
    b.heights = {}
    for n=0,p.floors do b.heights[n] = n*step end
    function b.window(n) return {floor=n+1,low=n*step,high=(n+1)*step-0.3} end
end

local function describe(p)
    if p.studio then return Building.new(Tower.describe(p)) end
    local b = {id=p.id,number=p.number,address=p.address,name=p.name,district=p.district,type=p.kind,category=p.class,seed=p.seed,
        style=p.style,skin=p.skin,shop=p.shop,layout=p.layout or "block",shared=p.shared,yard=p.yard,raised=p.raised,above=p.above,
        served=p.served,floors=p.floors,site=p,residents=true,
        spec={balconies=p.balconies,loft=p.loft,stairs=p.stairs,halves=p.halves,garden=p.garden,flip=p.flip,form=p.form,suite=p.suite}}
    for name,value in pairs(p.spacious and wide or slim) do b[name] = value end
    if b.layout=="villa" then
        Villa.measure(b,owner(p.address))
        p.floors,b.decor = #b.form,decor
    elseif p.resident then resident(p,b)
    else
        local width,depth = p.w,p.d or 18.24
        local margin = b.layout=="block" and 2*shell or 0
        b.w,b.d = width-margin,depth-margin
        b.x,b.z,b.y = p.x,p.front-p.facing*depth/2,Stock.level
        b.cos,b.sin,b.yaw,b.facing = p.facing,0,p.facing==1 and 0 or math.pi,p.facing
    end
    if b.layout=="block" and not p.resident then block(p,b)
    elseif not b.host then detached(p,b) end
    b.storeys = storeys(p)
    return Building.new(b)
end

-- How far balconies, stairs and gardens reach beyond the walls.
function Stock.reach(b)
    local x1,x2,z1,z2 = -b.w/2,b.w/2,-b.d/2,b.d/2
    for n=0,b.top do
        for _,s in ipairs(b.plans[n].spaces) do
            x1,x2,z1,z2 = math.min(x1,s.x1),math.max(x2,s.x2),math.min(z1,s.z1),math.max(z2,s.z2)
        end
    end
    return x1,x2,z1,z2
end

local function index(b)
    local x1,x2,z1,z2 = Stock.reach(b)
    local rx,rz = 0,0
    for _,p in ipairs({{x1,z1},{x1,z2},{x2,z1},{x2,z2}}) do
        local x,z = b:point(p[1],p[2])
        rx,rz = math.max(rx,math.abs(x-b.x)),math.max(rz,math.abs(z-b.z))
    end
    b.rx,b.rz = rx+0.5,rz+0.5
    b.reach = {x1=x1,x2=x2,z1=z1,z2=z2}
    near:add(b,b.x+24-b.rx,b.z+24-b.rz,b.x+24+b.rx,b.z+24+b.rz)
end

local function load()
    Stock.list,Stock.byNumber,Stock.units = {},{},{}
    for _,name in ipairs(sites) do
        for _,p in ipairs(require("games.linden.klint.homes.sites."..name)) do
            local b = describe(p)
            assert(not Stock.byNumber[b.number],b.id)
            Stock.list[#Stock.list+1],Stock.byNumber[b.number] = b,b
            for _,unit in ipairs(b.units) do
                assert(not Stock.units[unit.id],unit.id)
                Stock.units[unit.id] = unit
            end
            index(b)
        end
    end
end

-- The home that shares its house with the shops at this address.
function Stock.above(address)
    for _,b in ipairs(Stock.all()) do
        if b.above and b.address==address then return b end
    end
end

function Stock.all()
    if not Stock.list then load() end
    return Stock.list
end

-- Homes that reach into the 48 m cell around this point.
function Stock.near(x,z)
    Stock.all()
    return near:at(x+24,z+24) or lists
end

-- The home whose rooms, balconies or stairs cover this point.
function Stock.at(x,z)
    for _,b in ipairs(Stock.near(x,z)) do
        local u,v = b:locate(x,z)
        local r = b.reach
        if u>=r.x1 and u<=r.x2 and v>=r.z1 and v<=r.z2 then return b,u,v end
    end
end

return Stock
