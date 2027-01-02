-- Curtains, wallpaper and belongings look the same for every player, leave all doors free and change nothing that the
-- server knows. Entrances and the bedrooms of the poor are never bare.
local Dressing = require("games.linden.klint.homes.dressing")
local Game = require("games.linden")
local Level = require("games.linden.klint.homes.level")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local objects = require("engine.world").new(Game.layout).objects
local way,tall,deep,skin = 0.06,1.95,0.5,0.02

-- Keeps the middle and the reach of everything that is drawn.
local Record = {}
Record.__index = Record

function Record:add(x,y,z,...)
    local list = self.list
    list[#list+1] = {x,y,z,...}
end

function Record:box(x,y,z,w,h,d,color,angle)
    assert(w>0 and h>0 and d>0,"An empty box")
    local c,s = math.abs(math.cos(angle or 0)),math.abs(math.sin(angle or 0))
    self:add(x,y,z,c*w+s*d,h,s*w+c*d)
end

function Record:tube(x,y,z,u,v,w,r,tip)
    local a,b,c = math.abs(x-u),math.abs(y-v),math.abs(z-w)
    local length,round = math.sqrt(a*a+b*b+c*c),2*math.max(r,tip)
    local function reach(along) return along+round*math.sqrt(math.max(0,1-(along/length)^2)) end
    self:add((x+u)/2,(y+v)/2,(z+w)/2,reach(a),reach(b),reach(c))
end

function Record:triangle(x,y,z,u,v,w,a,b,d)
    local lowX,highX,lowY,highY = math.min(x,u,a),math.max(x,u,a),math.min(y,v,b),math.max(y,v,b)
    local lowZ,highZ = math.min(z,w,d),math.max(z,w,d)
    self:add((lowX+highX)/2,(lowY+highY)/2,(lowZ+highZ)/2,highX-lowX,highY-lowY,highZ-lowZ)
end

function Record:oval(x,y,z,rx,ry,rz) self:add(x,y,z,2*rx,2*ry,2*rz) end
function Record:vertexColors(color) return color end

local function dress(b,number)
    local record = setmetatable({list={}},Record)
    local _,_,faces = Level.shape(b,number)
    Dressing.draw(record,Storeys.get(objects,b,number),faces,objects,function() end)
    return record.list
end

-- Mats and rugs may lie in a doorway and tiles are a skin of the wall, anything else would stand in the way.
local function blocks(d,y,p)
    local across,along = d.upright and 1 or 3,d.upright and 3 or 1
    local line,middle = d.upright and d.x or d.z,d.upright and d.z or d.x
    return p[across+3]>skin and p[2]+p[5]/2>y+way and p[2]-p[5]/2<y+tall and math.abs(p[along]-middle)<(p[along+3]+d.width)/2-0.05
        and math.abs(p[across]-line)<p[across+3]/2+deep
end

local function check(b,number)
    local list,y = dress(b,number),b.heights[number]
    for _,d in ipairs(b.plans[number].doors) do
        for _,p in ipairs(list) do
            assert(not blocks(d,y,p),("%s: something hangs in a door of storey %d at %.2f / %.2f / %.2f"):format(b.id,number,p[1],p[2]-y,p[3]))
        end
    end
    return list
end

-- Everything drawn inside a room up to the height of a head.
local function count(b,number,s,list)
    local found,y = 0,b.heights[number]
    for _,p in ipairs(list) do
        if p[1]>s.x1 and p[1]<s.x2 and p[3]>s.z1 and p[3]<s.z2 and p[2]>y+way and p[2]<y+tall then found = found+1 end
    end
    return found
end

-- The cabinet with the letter boxes is the only thing of this size on a wall.
local function boxes(s,list)
    for _,p in ipairs(list) do
        local wide,deep = math.max(p[4],p[6]),math.min(p[4],p[6])
        if p[1]>s.x1 and p[1]<s.x2 and p[3]>s.z1 and p[3]<s.z2 and math.abs(wide-1.24)<0.001 and math.abs(deep-0.15)<0.001 then return true end
    end
end

-- Poor does not mean empty: where somebody sleeps or comes home there is something to see.
local function lived(b,number,list)
    local post
    for _,s in ipairs(b.plans[number].spaces) do
        local poor = s.kind=="bed" and s.unit.furnished and (s.unit.category=="arm" or s.unit.category=="slum")
        if poor or s.kind=="entrance" and not b.decor then
            post = post or s.kind=="entrance" and (b.site.facade=="layover" or boxes(s,list))
            assert(count(b,number,s,list)>=40,("%s: a bare %s on storey %d at %.2f / %.2f"):format(b.id,s.kind,number,s.x1,s.z1))
            assert(post or s.kind~="entrance",b.id..": no letter boxes")
        end
    end
end

local function same(one,other)
    assert(#one==#other,"Another player sees other belongings")
    for i,p in ipairs(one) do
        for k=1,6 do assert(p[k]==other[i][k],"Another player sees other belongings") end
    end
end

local storeys,pieces = 0,0
for _,b in ipairs(Stock.all()) do
    for number=0,b.top do
        local list = check(b,number)
        lived(b,number,list)
        storeys,pieces = storeys+1,pieces+#list
        if number==1 then same(list,dress(b,number)) end
    end
end
assert(pieces>storeys*200,"The homes are bare")
print(("Klint housing · %d storeys dressed with %d pieces, every door free"):format(storeys,pieces))
