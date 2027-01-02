-- Every painted window of a walkable home must show the kind of room that lies behind it, in all meshes close by.
local Facade = require("games.linden.klint.homes.facade")
local Openings = require("games.linden.klint.homes.openings")
local Stock = require("games.linden.klint.homes.stock")
local City = require("games.linden.klint.city")
local Houses = require("games.linden.klint.houses")
local motifs = {living=0,kitchen=1,bed=4,study=3,lounge=8,stair=11}
local bare = 12

-- Read the motif like room_lamp.glsl. Other colours belong to shops.
local function motif(color)
    local tag = math.floor(color/0x1000000)
    if tag~=0x19 and tag~=0x1a then return end
    local r,g = math.floor(color/65536)%256,math.floor(color/256)%256
    if r<40 or r>72 or r%8~=0 or g~=r+16 then return end
    return color%256-r-24
end

-- The street draws the upper storeys of flats above a shop.
local function street(mesh,b,detail)
    local cell = {x=math.floor(b.x/48+0.5)*48,z=math.floor(b.z/48+0.5)*48,solids={},seats={}}
    City.populate(cell)
    for _,house in ipairs(cell.houses) do
        if house.homes==b then Houses.draw(mesh,house,detail) end
    end
end

local function openings(b)
    local list = {}
    for n=0,b.top do
        local out = {}
        for _,f in ipairs(Openings.faces(b,n)) do out[f.name] = f end
        for _,o in ipairs(b.plans[n].openings) do
            if o.face then
                local x,z = b:point(o.upright and o.line or o.at,o.upright and o.at or o.line)
                list[#list+1] = {x=x,y=b.y+(o.low+o.high)/2,z=z,kind=o.space.kind,name=b.id.." level "..n.." "..o.space.kind.." "..o.face}
            end
        end
    end
    return list
end

local checked,missing,seen = 0,0,{}
for _,b in ipairs(Stock.all()) do
    if not b.host then
        for detail=0,1 do
            local panes = {}
            local mesh = setmetatable({},{__index=function() return function() return 0 end end})
            function mesh:triangle(x,y,z,_,_,_,u,v,w,color)
                local style = motif(color)
                if style then panes[#panes+1] = {x=(x+u)/2,y=(y+v)/2,z=(z+w)/2,style=style} end
            end
            Facade.draw(mesh,{x=0,z=0,homes={b}},detail)
            if b.above then street(mesh,b,detail) end
            for _,o in ipairs(openings(b)) do
                local before = checked
                for _,p in ipairs(panes) do
                    if math.abs(p.x-o.x)<0.25 and math.abs(p.z-o.z)<0.25 and math.abs(p.y-o.y)<0.4 then
                        assert(p.style==(motifs[o.kind] or bare),o.name.." shows motif "..p.style)
                        checked,seen[p.style] = checked+1,true
                    end
                end
                if checked==before then missing = missing+1 end
            end
        end
    end
end
for _,kind in ipairs({"living","kitchen","bed","stair"}) do assert(seen[motifs[kind]],"No window shows a "..kind) end
-- Small bathroom windows and bays that lie behind a shop have plain glass.
print(missing.." windows without a picture")
assert(checked>1000 and missing<checked/10,"Only "..checked.." windows found")
print(checked.." painted windows show the room behind them")
