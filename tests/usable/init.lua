-- Everything a place offers must work: each free spot is within reach on foot, each seat can be taken and left again,
-- and somebody can lie down on both sides of every bed. Give it the area, the start of the walk and, for a house, its home.
local Game = require("games.linden")
local Beds = require("games.linden.rest.beds")
local HomeBeds = require("games.linden.klint.homes.beds")
local Rest = require("games.linden.rest")
local Storeys = require("games.linden.klint.homes.storeys")
local Walk = require("tests.usable.walk")
-- Parts of the names of furniture that people expect to sit or lie on.
local inviting = {"sessel","sofa","stuhl","hocker","bank","liege","bett","whirlpool","sauna","_wc"}

local function name(item) return item.shape.file:match("([^/]+)/[^/]+$") end

-- All seats, beds and furniture of the place with their storey. Homes keep theirs per storey, the rest stands in the world.
local function collect(world,place)
    local seats,beds,items = {},{},{}
    local function inside(p) return p.x>place.x1 and p.x<place.x2 and p.z>place.z1 and p.z<place.z2 end
    for n=0,place.home and place.home.top or 0 do
        local level = place.home and Storeys.get(world.objects,place.home,n)
        for _,s in ipairs(level and level.seats or {}) do seats[#seats+1],s.listed = {n,s},true end
        for _,i in ipairs(level and level.items or {}) do items[#items+1] = i end
        local own = level and HomeBeds.near(world.objects,{x=place.home.x,z=place.home.z,state={floor=n}})
        for _,b in ipairs(own or {}) do beds[#beds+1] = {n,b} end
    end
    world.grid:visit(place.x1,place.z1,place.x2,place.z2,function(cell)
        for _,s in ipairs(cell.seats) do
            if inside(s) and s.object and not s.listed then seats[#seats+1],s.listed = {0,s},true end
        end
    end)
    for _,b in ipairs(Beds.list(world)) do if inside(b) then beds[#beds+1] = {0,b} end end
    for _,i in ipairs(world.objects.all) do if inside(i) then items[#items+1] = i end end
    return seats,beds,items
end

-- The nearest reached spot where the game offers exactly the wanted piece.
local function settle(world,walk,n,x,z,range,wanted)
    for _,s in ipairs(walk:spots(n,x,z,range)) do
        local p = Game.spawn(1,"Nora")
        p.x,p.z,p.state.floor = s.x,s.z,n
        if wanted(Game.interaction(world,p,{p})) then return p end
    end
end

return function(world,place)
    local walk = Walk.new(world,place):from(place.start.x,place.start.z)
    local seats,beds,items = collect(world,place)
    local failures,lying = {},0
    local function fail(n,text,x,z) failures[#failures+1] = ("level %d: %s at %.1f / %.1f"):format(n,text,x,z) end
    walk:closed(function(n,area,x,z) fail(n,("%.1f m2 closed off"):format(area),x,z) end)

    -- Taking the place and leaving it must both work, and nobody may end up inside the furniture.
    local function use(n,p,label,x,z,taken)
        if not (Game.action(world,p,{p},"use") and taken(p)) then return fail(n,label.." cannot be taken",x,z) end
        local up = Game.action(world,p,{p},"use") and not p.state.sitting and not p.state.bed
        if not up or walk.views[n]:blocked(p.x,p.z,Game.radius) then fail(n,"nobody gets up from "..label,x,z) end
    end
    for _,entry in ipairs(seats) do
        local n,s = unpack(entry)
        local p = settle(world,walk,n,s.x,s.z,1.5,function(action,to) return action=="sit" and to.x==s.x and to.z==s.z end)
        if p then use(n,p,name(s.object),s.x,s.z,function(q) return q.state.sitting and q.x==s.x and q.z==s.z end)
        else fail(n,"no way to sit on "..name(s.object),s.x,s.z) end
    end
    for _,entry in ipairs(beds) do
        local n,b = unpack(entry)
        for side=-1,b.pillow>0 and 1 or -1,2 do
            lying = lying+1
            local x,z = b:point(b.pillow>0 and side*b.halfWidth or 0,0)
            local p = settle(world,walk,n,x,z,b.pillow>0 and 1.4 or 2.2,function(action,to) return action=="rest" and to.id==b.id end)
            if p and b:lane(p)==(b.pillow>0 and side*b.pillow or b:lane(p)) then
                use(n,p,name(b.item),b.x,b.z,function(q)
                    return q.state.bed==b.id and Rest.get(world,b.id)==b and Game.state.decode(Game.state.encode(q.state)).bed==b.id
                end)
            else fail(n,"no way to lie on "..name(b.item),b.x,b.z) end
        end
    end
    for _,item in ipairs(items) do
        local kind = name(item):gsub("werkbank","")
        for _,part in ipairs(inviting) do
            if kind:find(part,1,true) and not item.shape.seats and not Beds.collect({item},0)[1] then
                fail(walk.top,name(item).." offers no place",item.x,item.z)
                break
            end
        end
    end
    assert(#failures==0,#failures.." problems\n"..table.concat(failures,"\n"))
    return #seats,lying
end
