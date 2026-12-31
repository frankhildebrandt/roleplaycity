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
    local missing = {}
    for n=0,b.top do
        for _,s in ipairs(b.plans[n].spaces) do
            if not found[s] and not Kinds[s.kind].closed and not well(b.plans[n],s) then
                missing[#missing+1] = name(b,n,s)
            end
        end
    end
    return missing
end

-- Name the districts to walk. The watcher may note every reached step.
return function(districts,watch)
    local world = require("engine.world").new(Game.layout)
    local failures,wanted,houses = {},{},0
    for _,district in ipairs(districts) do wanted[district] = true end
    for _,b in ipairs(Stock.all()) do
        if wanted[b.district] then
            houses = houses+1
            open(world,b)
            for _,text in ipairs(walk(world,b,watch)) do failures[#failures+1] = text end
        end
    end
    assert(houses>0,"No homes in these districts")
    assert(#failures==0,#failures.." rooms out of reach\n"..table.concat(failures,"\n",1,math.min(#failures,25)))
end
