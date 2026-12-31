local Flats = require("games.linden.klint.homes.flats")
local Slot = require("games.linden.klint.homes.slot")
local Units = require("games.linden.klint.homes.units")
local Block = {}
local shaft = 4.6
local common = {W="laundry",B="bins",C="cellar",G="lounge"}

-- "F3 S1 F2g" is a three-bay flat, a stairwell and a two-bay flat for the upper middle class.
local function read(row)
    local list = {}
    for kind,bays,class in (row or ""):gmatch("(%u)(%d+)(%l?)") do
        list[#list+1] = {kind=kind,bays=tonumber(bays),class=class~="" and class or nil}
    end
    return list
end

local function mix(bays,gap,seed)
    if bays*gap<5.1 or bays*gap<6.4 and seed%5==0 then return 0 end
    if bays==2 then return 1,1 end
    if gap<2.7 and bays==3 then return 1.5,1 end
    local living = seed%3==0 and bays*gap<16 and gap>2.7 and 1 or 2
    if bays-living>4 then living = bays-4 end
    local rest = bays-living
    return living,gap<2.7 and math.ceil(rest/2) or rest
end

-- Where every bedroom would be only one narrow bay wide, two bays become a room for a double bed.
local function sleeping(beds,bays,gap,seed)
    if gap<3.2 and beds==bays and (beds>2 or beds==2 and seed%2==0) then return beds-1 end
    return beds
end

local function flat(b,plan,s,item,seed)
    if item.kind=="U" then
        s.unit = assert(Units.below(b,plan.level,s),b.id)
        local bays = item.bays-1
        Flats.upper(s,bays,sleeping(math.min(bays,1+seed%2+(item.bays>3 and 1 or 0)),bays,s.gap,seed),seed)
        return
    end
    s.unit = Units.open(b,plan.level,item.class)
    s.unit.seed = seed
    if item.kind=="M" then
        s.unit.form = "Maisonette"
        s.unit.slot = {x1=s.x1,x2=s.x2,facade=s.facade,flip=s.flip}
        Flats.lower(s,item.bays-1,seed)
        plan:flight(s:x(s.stair.u),s:z(s.stair.v),s.side,s.stair.half,s.stair.v,plan.level+1,s.unit)
    else
        local living,beds = mix(item.bays,s.gap,seed)
        if b.rhythm and item.bays==3 then living,beds = 1,2 end
        if living==0 then
            s.unit.form = b.spec.loft and "Loft" or "Studio"
            Flats.studio(s)
        else
            s.unit.form = b.spec.loft and "Loft" or "Wohnung"
            Flats.rooms(s,living,sleeping(beds,item.bays-living,s.gap,seed),seed,b.rhythm and beds==1 and seed%2==0)
        end
    end
    local d = s:across(s.entry,s.depth,-1,"flat",0.94)
    d.unit = s.unit
end

-- The return stair climbs towards the facade. A common lobby fills the rest of its slot.
-- On the roof only a stair head remains, with a door to the deck.
local function stairwell(b,plan,s,upper,open)
    local length = math.min(shaft,s.depth)
    local lobby = open and math.min(s.depth,length+1.5) or s.depth
    plan:space("stair",s.x1,s.x2,s.facade,s:z(length),nil,"hall")
    if lobby-length>0.05 then plan:space("corridor",s.x1,s.x2,s:z(length),s:z(lobby),nil,"hall") end
    if s.depth-lobby>0.05 then plan:space("terrace",s.x1,s.x2,s:z(lobby),s:z(s.depth),nil,"roof") end
    if open then plan:door((s.x1+s.x2)/2,s:z(lobby),false,s.side,"service",0.94) end
    if upper then plan:flight((s.x1+s.x2)/2,s:z(length),s.side,s.width/2-0.15,length,upper) end
end

local function cabin(b,plan,s)
    local inner = s.depth-2.3
    plan:space("lift",s.x1,s.x2,s:z(inner),s:z(s.depth))
    plan:space("solid",s.x1,s.x2,s.facade,s:z(inner))
    local d = plan:door((s.x1+s.x2)/2,s:z(s.depth),false,0,"lift",1.3)
    d.automatic = true
    plan.lift = {x=(s.x1+s.x2)/2,z=s:z(inner+1.15),w=s.width-0.3,d=2}
end

local function shared(plan,s,kind)
    plan:space(kind,s.x1,s.x2,s.facade,s:z(s.depth))
    plan:door((s.x1+s.x2)/2,s:z(s.depth),false,-s.side,"service",0.96)
end

local function entrance(b,plan,s)
    plan:space("entrance",s.x1,s.x2,s.facade,s:z(s.depth),nil,"hall")
    local d = plan:door((s.x1+s.x2)/2,s.facade,false,s.side,"street",1.1)
    d.street = true
end

local function balcony(b,plan,s,item,seed)
    local style = b.spec.balconies
    if not style or plan.level==0 or not s.unit or item.kind=="U" then return end
    if style=="some" and seed%3==0 then return end
    local bays = math.min(2,item.bays)
    local at = s.flip and s.x2-bays*s.gap or s.x1
    plan:space("balcony",at+0.25,at+bays*s.gap-0.25,s.facade,s.facade-s.side*1.5,s.unit)
    plan:door(s:x(s.gap/2),s.facade,false,s.side,"terrace",0.9).unit = s.unit
end

-- The villas already have deep terraces. One of the outer bays opens onto the free part of each.
local function terrace(b,plan,s)
    if not b.terrace or s.side==1 or plan.level==0 or not s.unit then return end
    local x1,x2 = b.terraces(plan.level)
    plan:space("balcony",x1,x2,s.facade,s.facade+b.terrace,s.unit)
    for _,u in ipairs({s.gap/2,s.width-s.gap/2}) do
        local x = s:x(u)
        if x-s.gap/2>x1-0.3 and x+s.gap/2<x2+0.3 then
            plan:door(x,s.facade,false,s.side,"terrace",0.9).unit = s.unit
            return
        end
    end
end

function Block.row(b,plan,text,facade,inner,upper,open)
    local x,seed = -b.w/2,b.seed+plan.level*31+(facade<0 and 17 or 0)
    local previous
    for i,item in ipairs(read(text)) do
        local width = item.bays*b.gap
        local s = Slot.new(plan,x,x+width,facade,inner,previous=="F" and i%2==0)
        s.gap,s.strip = b.gap,b.strip
        if item.kind=="F" or item.kind=="M" or item.kind=="U" then
            flat(b,plan,s,item,seed+i*7)
            balcony(b,plan,s,item,seed+i*7)
            terrace(b,plan,s)
        elseif item.kind=="S" then stairwell(b,plan,s,upper,open)
        elseif item.kind=="E" then cabin(b,plan,s)
        elseif item.kind=="H" then entrance(b,plan,s)
        elseif item.kind=="V" then plan:space("void",x,x+width,facade,inner)
        elseif item.kind=="T" then plan:space("terrace",x,x+width,facade,inner,nil,"roof")
        elseif common[item.kind] then shared(plan,s,common[item.kind])
        else plan:space("solid",x,x+width,facade,inner) end
        x,previous = x+width,item.kind
    end
    assert(text=="" or math.abs(x-b.w/2)<0.01,b.id.." "..plan.level.." "..text)
end

-- One corridor serves both sides. It ends at closed shop floors and only runs past doors.
local function corridor(b,plan,spec,front,rear)
    local left,right = -b.w/2,b.w/2
    local cut = spec.hall
    if cut then left,right = left+cut[1]*b.gap,left+cut[2]*b.gap end
    plan:space(spec.open and "terrace" or "corridor",left,right,rear,front,nil,spec.open and "roof" or "hall")
    if not cut then return end
    local rest = spec.void and "void" or "solid"
    if left>-b.w/2+0.01 then plan:space(rest,-b.w/2,left,rear,front) end
    if right<b.w/2-0.01 then plan:space(rest,right,b.w/2,rear,front) end
end

function Block.storey(b,plan,spec,upper)
    local front = b.d/2-b.front
    local rear = front-b.corridor
    corridor(b,plan,spec,front,rear)
    Block.row(b,plan,spec.front,b.d/2+(plan.level==0 and b.porch or 0),front,upper,spec.open)
    Block.row(b,plan,spec.rear,-b.d/2,rear,upper,spec.open)
end

return Block
