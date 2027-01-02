local Facade = require("games.linden.klint.homes.studio.foghorn.facade")
local Looks = require("games.linden.klint.homes.studio.foghorn.looks")
local Tower = require("games.linden.klint.homes.studio.tower")
-- Foghorn Sound at 10 Ravenmere Drive: an old tower of brick and copper. The studio fills three storeys, the live room
-- two of them. Four ateliers and a penthouse look out over the park.
local Foghorn = {}
local oak,left,right,front,rear = 0x4a3020,-16.88,16.88,13.38,-9.4
local way = {z1=0.4,z2=2.8}

local function venue(plan,scene,look,x1,x2,z1,z2,open,lit)
    local s = plan:space("venue",x1,x2,z1,z2,nil,open)
    s.scene,s.look,s.lit = scene,Looks[look],lit
    return s
end

local function door(plan,x,z,upright,swing,width)
    local d = plan:door(x,z,upright,swing,"room",width or 0.96)
    d.paint = oak
    return d
end

local function solid(plan,x1,x2,z1,z2) plan:space("solid",x1,x2,z1,z2) end

-- Hall, mailboxes and three shops for rent at the street, bins and the loading room behind the lifts.
local function ground(plan)
    local entry = plan:door(-1.407,front,false,-1,"lobby",2.2)
    entry.street,entry.wide,entry.height = true,2.3,2.7
    venue(plan,"hall","hall",-8.44,5.63,2.8,front,"hall",true)
    venue(plan,"lifts","hall",-7.5,7.6,0.4,2.8,"hall")
    for i,shop in ipairs({{left,-8.44},{5.63,11.25},{11.25,right}}) do
        venue(plan,"vacant","vacant",shop[1],shop[2],2.8,front,nil,"front").seed = i
        plan:door((shop[1]+shop[2])/2+(i==1 and 0 or -1.407),front,false,-1,"street",1).height = 2.5
    end
    plan:space("bins",-12.4,-7.5,-3.6,2.8)
    plan:door(-7.5,1.6,true,-1,"service",0.96)
    venue(plan,"loading","plain",7.6,14.4,-4.6,2.8)
    plan:door(7.6,1.6,true,1,"service",1.1)
    solid(plan,left,-12.4,-front,2.8)
    solid(plan,-12.4,-7.5,-front,-3.6)
    solid(plan,-7.5,7.6,-front,-2.5)
    solid(plan,-7.5,-1.9,-2.5,-1.9)
    solid(plan,7.6,14.4,-front,-4.6)
    solid(plan,14.4,right,-front,2.8)
end

-- The corridor, the inner stair and the lavatories lie in the same place on all three storeys of the studio.
local function spine(plan,store,upper)
    venue(plan,"way","studio",-7.5,right,way.z1,way.z2,"way","right")
    venue(plan,nil,"studio",15.2,right,-4.2,way.z1,"way","right")
    local well = plan:space("stair",7.6,10.8,-4.2,way.z1,nil,"way")
    well.look = Looks.studio
    if upper then plan:flight(9.2,way.z1,1,1.45,4.6,plan.level+1) end
    for i=0,1 do
        venue(plan,"wash","wash",10.8+i*2.2,13+i*2.2,-2.6,way.z1)
        door(plan,11.5+i*2.2,way.z1,false,-1,0.86)
    end
    venue(plan,store,"plain",7.6,right,rear,-4.2)
    door(plan,16.04,-4.2,false,-1)
end

local function record(plan)
    spine(plan,"instruments",true)
    venue(plan,"lounge","studio",0,11.25,2.8,front,"way","front")
    venue(plan,"pantry","studio",11.25,right,2.8,front,"way","front right")
    venue(plan,"control","control",-7.5,0,6.2,front)
    venue(plan,"lock","lock",-7.5,-4.9,2.8,6.2)
    venue(plan,"machines","plain",-4.9,0,2.8,6.2)
    venue(plan,"live","live",left,-7.5,-7,front).tall = 8.74
    venue(plan,"booth","booth",-7.5,-3,-7,-2.5)
    venue(plan,"amps","lock",left,-7.5,rear,-7)
    door(plan,-6.2,2.8,false,1,1.06)
    door(plan,-6.2,6.2,false,1,1.06).hinge = -1
    door(plan,-7.5,4.5,true,-1,1.3)
    door(plan,-1,6.2,false,-1)
    door(plan,-7.5,-3.3,true,1)
    door(plan,-9,-7,false,-1)
    Tower.inner(plan,-7.5,9.8,true,3.6,9.3,11)
    Tower.inner(plan,-7.5,-5.4,true,1.7,9.4,10.8)
    Tower.inner(plan,-7,-13,false,1.9,9.4,10.8)
end

local function produce(plan)
    spine(plan,"workshop",true)
    plan:space("void",left,-7.5,-7,front)
    venue(plan,"second","control",-7.5,0,2.8,10,"second")
    venue(plan,"corner","control",-3.4,0,10,front,"second","front")
    venue(plan,"vocals","booth",-7.5,-3.4,10,front)
    venue(plan,"edit","edit",0,5.63,2.8,9)
    venue(plan,"master","master",5.63,11.25,2.8,10)
    venue(plan,"cast","edit",11.25,right,2.8,7.4)
    venue(plan,"speakers","booth",11.25,right,7.4,front,nil,"front right")
    for _,x in ipairs({-1.2,1.2,6.9,12.4}) do door(plan,x,2.8,false,1) end
    door(plan,-4.1,10,false,1)
    door(plan,16,7.4,false,1)
    Tower.inner(plan,10,-5.9,false,1.9,13.8,15.2)
    Tower.inner(plan,7.4,13.4,false,2.9,13.8,15.2)
end

local function rehearse(plan)
    spine(plan,"archive")
    venue(plan,"rehearsal","rehearsal",left,-7.5,-1.6,9.2)
    venue(plan,"office","studio",-7.5,2.81,2.8,front,nil,"front")
    venue(plan,"meeting","studio",2.81,8.44,2.8,front,nil,"front")
    venue(plan,"writers","writers",8.44,right,2.8,front,nil,"front right")
    door(plan,-7.5,1.6,true,-1,1.2)
    for _,x in ipairs({-2,4.2,10}) do door(plan,x,2.8,false,1) end
end

-- Two ateliers share a storey. Their own stair beside the lifts leads to the other two.
local function ateliers(plan)
    local x1,x2,z1,z2 = -13.6,15.6,-8.2,10.2
    local n = plan.level
    local hall = plan:space("corridor",-7.5,10.8,way.z1,way.z2,nil,"hall")
    local well = plan:space("stair",7.6,10.8,-4.2,way.z1,nil,"hall")
    hall.look,well.look = Looks.landing,Looks.landing
    if n==4 then plan:flight(9.2,way.z1,1,1.45,4.6,5) end
    local west,east = Looks.ateliers[n*2-7],Looks.ateliers[n*2-6]
    local a = Tower.flat(plan.building,plan,"g",411+n*4,{form="Atelier",
        {"living",x1,1,2.8,z2,open="day",lit=true,look=west.day,scene=west.scene},
        {"kitchen",x1,-7.5,-0.6,2.8,open="day",lit=true,look=west.day,scene="kitchen"},
        {"hall",-9.1,-7.5,-4,-0.6,look=west.night},
        {"bath",x1,-9.1,-4,-0.6},
        {"bed",x1,-7.5,z1,-4,lit=true,look=west.night},
    })
    local b = Tower.flat(plan.building,plan,"g",414+n*4,{form="Atelier",
        {"living",1,x2,2.8,z2,open="day",lit=true,look=east.day,scene=east.scene},
        {"kitchen",10.8,x2,-0.9,2.8,open="day",lit=true,look=east.day,scene="galley"},
        {"hall",10.8,12.3,-4.2,-0.9,look=east.night},
        {"bath",12.3,x2,-4.2,-0.9},
        {"bed",7.6,x2,z1,-4.2,lit=true,look=east.night},
    })
    plan:door(-3.6,2.8,false,1,"flat",1).unit = a
    plan:door(-8.3,-0.6,false,-1,"room").unit = a
    plan:door(-9.1,-2.3,true,-1,"room").unit = a
    plan:door(-8.3,-4,false,-1,"room").unit = a
    plan:door(4.6,2.8,false,1,"flat",1).unit = b
    plan:door(11.55,-0.9,false,-1,"room").unit = b
    local bath = plan:door(12.3,-2.5,true,1,"room")
    bath.unit,bath.hinge = b,-1
    plan:door(11.55,-4.2,false,-1,"room").unit = b
end

-- The loft stands back from the edge of the roof. Its terrace runs around two sides.
local function penthouse(plan)
    local x1,x2,z1,z2 = -9.5,15.6,-8.2,7
    plan:space("corridor",-7.5,7.6,way.z1,way.z2).look = Looks.landing
    local day,night = Looks.loft.day,Looks.loft.night
    local unit = Tower.flat(plan.building,plan,"r",431,{form="Loft",
        {"living",7.6,x2,-2.5,z2,open="day",lit=true,look=day,scene="loft"},
        {"living",-1,7.6,2.8,z2,open="day",lit=true,look=day,scene="dining"},
        {"kitchen",x1,-1,2.8,z2,open="day",lit="front",look=day,scene="island"},
        {"hall",x1,-7.5,z1,2.8,lit="left",look=night,scene="gallery"},
        {"study",-7.5,1,z1,-2.5,lit=true,look=night,scene="study"},
        {"bath",1,7.6,z1,-2.5},
        {"bed",7.6,x2,z1,-2.5,lit=true,look=night,scene="bedroom"},
        {"terrace",-13.6,x1,z1,10.2,open="roof",scene="roof"},
        {"terrace",x1,x2,z2,10.2,open="roof",scene="front"},
    })
    plan:door(3.4,2.8,false,1,"flat",1).unit = unit
    for _,d in ipairs({{-8.6,2.8,false,-1},{-7.5,-5.2,true,1},{12.6,-2.5,false,-1},{7.6,-4.4,true,-1}}) do
        plan:door(d[1],d[2],d[3],d[4],"room").unit = unit
    end
    for _,i in ipairs({1,5,8}) do
        local d = plan:door(x1+(i-0.5)*(x2-x1)/9,z2,false,-1,"terrace",1.5)
        d.unit,d.wide,d.height = unit,2.2,3.9
    end
end

local plans = {[0]=ground,record,produce,rehearse,ateliers,ateliers,penthouse}

function Foghorn.storey(b,plan,n)
    plan.building = b
    plans[n](plan)
end

local scenes = {}
for _,part in ipairs({"street","record","produce","rehearse","homes"}) do
    for name,scene in pairs(require("games.linden.klint.homes.studio.foghorn."..part)) do scenes[name] = scene end
end
local fitout = require("games.linden.klint.homes.studio.fitout")(scenes)
Foghorn.well,Foghorn.sash = Looks.well,Looks.sash
Foghorn.draw,Foghorn.label,Foghorn.number = Facade.draw,Facade.label,{1.55,0.425}
Foghorn.decor,Foghorn.fitout = fitout.decor,fitout.draw

return Foghorn
