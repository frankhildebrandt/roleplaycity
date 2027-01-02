-- The pieces on the roofs of Klint keep their places on every level, stay inside the parapets and apart from each other,
-- the stair heads and the advertisements. On shared roofs the colliders are exactly the boxes that the facade draws.
local Layout = require("games.linden.scenery.rooftops.layout")
local Programmes = require("games.linden.klint.rooftops.programmes")
local Roofing = require("games.linden.scenery.rooftops.roofing")
local Rooftops = require("games.linden.scenery.rooftops")
local Slopes = require("games.linden.scenery.rooftops.slopes")
local Spot = require("games.linden.scenery.rooftops.spot")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Terrace = require("games.linden.klint.rooftops.terrace")
local board = require("games.linden.klint.rooftops.boards")
local boards = require("games.linden.klint.transit.boards")
local dice = require("games.linden.scenery.rooftops.dice")
local solids = require("games.linden.scenery.rooftops.solids")
local look = {wall=0xffffff,trim=0xffffff}

local function overlap(a,b)
    return math.abs(a.x-b.x)*2<a.w+b.w-1e-6 and math.abs(a.z-b.z)*2<a.d+b.d-1e-6
end

local function inside(field,r,name)
    assert(math.abs(r.x-field.x)+r.w/2<=field.w/2+1e-6 and math.abs(r.z-field.z)+r.d/2<=field.d/2+1e-6,name.." leaves its roof")
end

local function apart(list,blocked,name)
    for i,a in ipairs(list) do
        for j=1,i-1 do assert(not overlap(a,list[j]),name.." has pieces inside each other") end
        for _,b in ipairs(blocked) do assert(not overlap(a,b),name.." builds on something that stands there") end
    end
end

-- Only the horizontal reach of a piece, for every primitive of its mesh.
local function reach(piece,detail,seed)
    local x,z,low = 0,0,math.huge
    local function put(u,y,v) x,z,low = math.max(x,math.abs(u)),math.max(z,math.abs(v)),math.min(low,y) end
    local g = setmetatable({},{__index=function() return function() return 0 end end})
    local k = {detail=detail,g=g,b={x=0,y=0,z=0,facing=1}}
    function k:box(a,y,b,w,h,d) put(math.abs(a)+w/2,y-h/2,math.abs(b)+d/2) end
    function k:tri(a,y,b,c,v,d,e,t,f) put(a,y,b) put(c,v,d) put(e,t,f) end
    function k:tube(a,y,b,c,v,d,r,tip)
        local side = math.max(r,tip)
        put(math.abs(a)+(a==c and side or 0),y,math.abs(b)+(b==d and side or 0))
        put(math.abs(c)+(a==c and side or 0),v,math.abs(d)+(b==d and side or 0))
    end
    function k:joint(a,y,b,w,d) put(math.abs(a)+w/2,y,math.abs(b)+d/2) end
    piece.draw(Spot.new(k,0,0,0,0),look,dice(seed))
    return x,z,low
end

local pieces = 0
for _,name in ipairs({"houses","machines","glass","life","towers"}) do
    for key,piece in pairs(require("games.linden.scenery.rooftops."..name)) do
        if type(piece)=="function" then piece = piece(5,3.5) end
        for detail=0,3 do
            for seed=1,20 do
                local x,z,low = reach(piece,detail,seed)
                assert(x<=piece.w/2+0.36 and z<=piece.d/2+0.36,("%s reaches %.2f / %.2f on level %d"):format(key,x,z,detail))
                assert(low==math.huge or low<0.2,key.." floats")
            end
        end
        pieces = pieces+1
    end
end

-- The chimney of a pitched roof stands on a quarter without a window, whichever way the ridge runs.
local panes = 0
for seed=1,200 do
    for _,along in ipairs({true,false}) do
        local w,d = 11,15
        local k = {detail=1,b={x=0,y=0,z=0,facing=1}}
        function k:tri(a,_,b,c,_,e,f,_,g)
            local left,right = math.min(a,c,f),math.max(a,c,f)
            local rear,front = math.min(b,e,g),math.max(b,e,g)
            if right-left<5 and front-rear<5 then
                panes = panes+1
                assert(left>w/4+0.5 or right<w/4-0.5 or rear>-d/4+0.6 or front<-d/4-0.6,"A chimney stands in a window")
            end
        end
        Slopes.draw(k,w,d,0,2.7,along,seed)
    end
end
assert(panes>1000)

local styles,placed = {},0
for style in pairs(Programmes.styles) do styles[#styles+1] = style end
table.sort(styles)
for _,style in ipairs(styles) do
    local seen = {}
    for seed=1,300 do
        local field = {x=2,z=-1,w=8+seed%27,d=9+seed%22}
        local blocked = {{x=3,z=1,w=2,d=2}}
        local programme,roofing = Programmes.of(style,seed,field.w*field.d)
        assert(Roofing.kinds[roofing],roofing)
        local list,again = Rooftops.plan(field,blocked,programme,seed),Rooftops.plan(field,blocked,programme,seed)
        apart(list,blocked,style)
        for i,p in ipairs(list) do
            inside(field,p,style)
            assert(p.x==again[i].x and p.z==again[i].z and p.piece==again[i].piece,style.." moves its pieces")
            seen[p.piece] = true
        end
        placed = placed+#list
    end
    for _,group in ipairs({"base","extras","fine"}) do
        for _,entry in ipairs(Programmes.styles[style][group]) do assert(seen[entry[1]],style.." never shows one of its pieces") end
    end
end
assert(not Layout.new({x=0,z=0,w=3,d=3},nil,dice(1)):take(4,2))

-- Every box that stops somebody belongs to a piece. A way of 80 centimetres leads around each of them.
local world = require("engine.world").new(require("games.linden").layout)
local shared,walls = 0,0
for _,b in ipairs(Stock.all()) do
    if b.storeys[b.top].open and Terrace.open(b) then
        local plan,count = b.plans[b.top],0
        local level = {number=b.top,building=b,y=b.heights[b.top],solid=function(_,x,y,z,w,h,d)
            count = count+1
            assert(w>0 and h>0 and d>0 and y>=b.heights[b.top]-0.01 and y<b.heights[b.top]+1.95,("%s %.3f %.3f %.3f %.3f"):format(b.id,w,h,d,y-b.heights[b.top]))
        end}
        Terrace.solids(level)
        local stand = {board(b)}
        for _,s in ipairs(plan.spaces) do
            if s.kind~="terrace" then stand[#stand+1] = {x=(s.x1+s.x2)/2,z=(s.z1+s.z2)/2,w=s.x2-s.x1,d=s.z2-s.z1} end
        end
        for _,d in ipairs(plan.doors) do stand[#stand+1] = {x=d.x,z=d.z,w=2,d=4} end
        local list = b.roofscape.list
        apart(list,stand,b.id)
        local boxes = 0
        for i,p in ipairs(list) do
            inside({x=0,z=0,w=b.w,d=b.d},p,b.id)
            for j=1,i-1 do
                local q = list[j]
                local gap = math.max(math.abs(p.x-q.x)-(p.w+q.w)/2,math.abs(p.z-q.z)-(p.d+q.d)/2)
                assert(gap>=0.8,b.id.." leaves no way between two pieces")
            end
            boxes = boxes+#solids(p)
        end
        assert(#list>=4 and boxes==count,b.id)
        assert(#Storeys.get(world.objects,b,b.top).solids>count,b.id.." misses the colliders of its roof")
        shared,walls = shared+1,walls+count
    end
end
assert(shared>=22)

-- Each advertisement on a roof keeps its feet free.
local free = 0
for _,p in ipairs(boards) do
    world.grid:visit(p.x-48,p.z-48,p.x+48,p.z+48,function(cell)
        for _,b in ipairs(cell.houses or {}) do
            if b.board and math.abs(b.x-p.x)<=b.w/2+0.5 and math.abs(b.z-p.z)<=b.d/2+0.5 then free = free+1 end
        end
    end)
end
assert(free>=6)
print(("Klint roofs · %d pieces, %d places in %d programmes, %d shared roofs with %d colliders"):format(pieces,placed,#styles,shared,walls))
