-- Walk every storey of every home from the pavement. Each room, balcony and shared space must be within reach.
local Game = require("games.linden")
local Kinds = require("games.linden.klint.homes.kinds")
local Levels = require("games.linden.levels")
local Lift = require("games.linden.klint.homes.lift")
local Motion = require("games.linden.doors.motion")
local Plan = require("games.linden.klint.homes.plan")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local step = 0.15
-- Somebody stands beside a bed and in front of everything else that is used.
local used = {bett="side",schlafsack="side",_wc="front",waschbecken="front",waschtisch="front",dusche="front",wanne="front",
    kueche="front",kochzeile="front",kombuese="front",motel_spuele="front",schrank="front",ankleide="front"}

local function open(world,b)
    for n=0,b.top do
        for _,door in ipairs(Storeys.get(world.objects,b,n).doors) do
            world.open[door.id] = true
            Motion.advance(world,door)
        end
    end
end

-- The top landing of a stair is only the open well that people leave through its door.
local function well(plan,s)
    if s.kind~="stair" and s.kind~="landing" then return false end
    for _,f in ipairs(plan.flights) do
        if f.x>s.x1 and f.x<s.x2 and f.z>=s.z1-0.01 and f.z<=s.z2+0.01 then return false end
    end
    return true
end

local function name(b,n,s)
    return ("%s level %d %s %s at %.1f / %.1f"):format(b.id,n,s.unit and s.unit.label or "",s.kind,(s.x1+s.x2)/2,(s.z1+s.z2)/2)
end

local function walk(world,b,watch)
    local r,seen,queue,head,found = b.reach,{},{},1,{}
    local function visit(n,i,j)
        local key = n*4194304+(i+1024)*2048+j+1024
        if not seen[key] then
            seen[key] = true
            queue[#queue+1] = {n,i,j}
        end
    end
    local front = b.d/2+4
    for i=-16,16 do
        local x,z = b:point(i*step,math.floor(front/step)*step)
        if not world:blocked(x,z,Game.radius) then visit(0,i,math.floor(front/step)) end
    end
    while queue[head] do
        local n,i,j = unpack(queue[head])
        head = head+1
        local u,v = i*step,j*step
        local x,z = b:point(u,v)
        local plan = b.plans[n]
        for _,s in ipairs(plan.spaces) do
            if not found[s] and u>s.x1 and u<s.x2 and v>s.z1 and v<s.z2 then found[s] = true end
        end
        if watch then watch(n,i,j) end
        local car = plan.lift and Lift.cabin({x=x,z=z,state={floor=n}})
        for _,to in ipairs(car and car.order or {}) do
            if to~=n and not Levels.view(world,to):blocked(x,z,Game.radius) then visit(to,i,j) end
        end
        for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
            local a,c = i+d[1],j+d[2]
            local p,q = a*step,c*step
            local px,pz = b:point(p,q)
            local other = Stock.at(px,pz)
            if p>r.x1-3 and p<r.x2+3 and q>r.z1-3 and q<r.z2+5 and (not other or other==b) then
                if not Levels.view(world,n):blocked(px,pz,Game.radius) then
                    local player = {x=px,z=pz,state={floor=n}}
                    Levels.advance(world,player,z,x)
                    local to = player.state.floor or 0
                    if math.abs(Levels.view(world,to):height(px,pz)-Levels.view(world,n):height(x,z))<0.62 then visit(to,a,c) end
                end
            end
        end
    end
    local function near(n,u,v)
        local a,c = math.floor(u/step+0.5),math.floor(v/step+0.5)
        for i=a-2,a+2 do
            for j=c-2,c+2 do
                if seen[n*4194304+(i+1024)*2048+j+1024] then return true end
            end
        end
    end
    local missing = {}
    for n=0,b.top do
        for _,s in ipairs(b.plans[n].spaces) do
            if not found[s] and not Kinds[s.kind].closed and not well(b.plans[n],s) then
                missing[#missing+1] = name(b,n,s)
            end
        end
    end
    return missing,near
end

local function approach(item)
    for part,way in pairs(used) do
        if item.shape.file:find(part,1,true) then return way end
    end
end

-- Places half a step beside or before a piece, in its own frame.
local function places(item)
    local way,size = approach(item),item.shape.bounds
    local scale = item.scale or 1
    local w,d = size.w/2+0.42/scale,size.d/2+0.42/scale
    if way=="front" then return {{size.x,size.z+d}} end
    return way and {{size.x-w,size.z},{size.x+w,size.z}} or {}
end

-- Furniture that nobody can get to is as bad as a closed room.
local function cramped(world,b,near)
    local list = {}
    for n=0,b.top do
        for _,item in ipairs(Storeys.get(world.objects,b,n).items) do
            local spots,free = places(item),nil
            for _,p in ipairs(spots) do
                local u,v = b:locate(item.x+item.c*p[1]+item.s*p[2],item.z-item.s*p[1]+item.c*p[2])
                free = free or near(n,u,v)
            end
            if #spots>0 and not free and item.room then list[#list+1] = name(b,n,item.room)..": no way to "..item.shape.file:match("([^/]+)/[^/]+$") end
        end
    end
    return list
end

-- Name the districts to walk, or pass the ids of single houses. The watcher may note every reached step.
return function(districts,watch,ids)
    local world = require("engine.world").new(Game.layout)
    local failures,wanted,houses = {},{},0
    for _,name in ipairs(ids or districts) do wanted[name] = true end
    for _,b in ipairs(Stock.all()) do
        if wanted[ids and b.id or b.district] then
            houses = houses+1
            open(world,b)
            local missing,near = walk(world,b,watch)
            for _,list in ipairs({missing,cramped(world,b,near)}) do
                for _,text in ipairs(list) do failures[#failures+1] = text end
            end
        end
    end
    assert(houses>0,"No homes in these districts")
    assert(#failures==0,#failures.." places out of reach\n"..table.concat(failures,"\n",1,math.min(#failures,25)))
end
