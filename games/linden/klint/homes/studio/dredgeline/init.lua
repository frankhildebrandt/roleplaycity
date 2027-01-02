local Facade = require("games.linden.klint.homes.studio.dredgeline.facade")
local Looks = require("games.linden.klint.homes.studio.dredgeline.looks")
local Tower = require("games.linden.klint.homes.studio.tower")
-- Dredgeline at 26 East Cut Avenue: a block of raw concrete above Malik Foods. Beats, bands and music videos on three
-- storeys, four ateliers and a loft with a square terrace on top.
local Dredgeline = {}
local left,right,front,rear,core = -17.88,17.88,14.88,-12.2,-1.3
local way = {z1=1.6,z2=4}
local ink = 0x2a3338

local function venue(plan,scene,look,x1,x2,z1,z2,open,lit)
    local s = plan:space("venue",x1,x2,z1,z2,nil,open)
    s.scene,s.look,s.lit = scene,Looks[look],lit
    return s
end

local function door(plan,x,z,upright,swing,width)
    local d = plan:door(x,z,upright,swing,"room",width or 0.96)
    d.paint = ink
    return d
end

-- The hall lies beside the grocer, two shops for rent follow. Behind the lifts are the loading room and the bins.
local function ground(plan)
    local hall,shops = {-3.576,7.152},{{7.152,12.52,11.75},{12.52,right,13.75}}
    local entry = plan:door(1.788,front,false,-1,"lobby",2.2)
    entry.street,entry.wide,entry.height = true,2.3,2.7
    venue(plan,"hall","hall",hall[1],hall[2],way.z2,front,"hall",true)
    venue(plan,"lifts","hall",-5,10.1,way.z1,way.z2,"hall")
    for i,shop in ipairs(shops) do
        venue(plan,"vacant","vacant",shop[1],shop[2],way.z2,front,nil,"front").seed = i+1
        plan:door(shop[3],front,false,-1,"street",1).height = 2.5
    end
    plan:space("bins",-10,-5,-3.6,way.z2)
    plan:door(-5,2.8,true,1,"service",0.96)
    venue(plan,"loading","plain",10.1,right,-4.6,way.z2)
    plan:door(10.1,2.8,true,1,"service",1.1)
    for _,s in ipairs({{left,hall[1],way.z2,front},{left,-10,-front,way.z2},{-10,-5,-front,-3.6},{-5,10.1,-front,core},
        {4.5,10.1,core,-0.7},{10.1,right,-front,-4.6}}) do
        plan:space("solid",s[1],s[2],s[3],s[4])
    end
end

-- Corridor, inner stair and lavatories lie in the same place on all three storeys of the studio.
local function spine(plan,upper)
    venue(plan,"way","studio",left,right,way.z1,way.z2,"way")
    venue(plan,nil,"studio",10.1,13.6,core,way.z1,"way")
    plan:space("stair",-8.2,-5,-3,way.z1,nil,"way").look = Looks.studio
    if upper then plan:flight(-6.6,way.z1,1,1.45,4.6,plan.level+1) end
    for i=0,1 do
        venue(plan,"wash","wash",13.6+i*2.14,15.74+i*2.14,core,way.z1)
        door(plan,14.3+i*2.14,way.z1,false,-1,0.86)
    end
end

local function record(plan)
    spine(plan,true)
    venue(plan,"lounge","lounge",left,-7.152,way.z2,front,"way","front left")
    venue(plan,"bar","lounge",-7.152,0,way.z2,front,"way","front")
    venue(plan,"cast","cell",0,7.152,way.z2,8.6)
    venue(plan,"talk","booth",0,7.152,8.6,front,nil,"front")
    venue(plan,"listening","lounge",7.152,right,way.z2,front,nil,"front right")
    venue(plan,"live","live",-5,12,rear,core).tall = 8.14
    venue(plan,"booth","booth",12,right,-6.4,core)
    venue(plan,"stone","stone",12,right,rear,-6.4)
    venue(plan,"control","control",-14,-5,rear,-3)
    venue(plan,"lock","lock",-10.6,-8.2,-3,way.z1)
    venue(plan,"machines","plain",left,-10.6,-3,way.z1)
    venue(plan,"instruments","plain",left,-14,rear,-3)
    door(plan,1.3,way.z2,false,1)
    door(plan,6.2,8.6,false,1)
    door(plan,8.6,way.z2,false,1)
    door(plan,11,core,false,-1,1.3)
    door(plan,12.8,core,false,-1)
    door(plan,12,-8,true,1)
    door(plan,-5,-4,true,1)
    door(plan,-9.4,way.z1,false,-1,1.06)
    door(plan,-9.4,-3,false,-1,1.06)
    door(plan,-10.6,-0.6,true,-1)
    door(plan,-16,-3,false,-1)
    Tower.inner(plan,-5,-8.2,true,4.4,6.1,7.8)
    Tower.inner(plan,12,-3.9,true,1.7,6.2,7.6)
    Tower.inner(plan,12,-10.2,true,2,6.2,7.6)
    Tower.inner(plan,8.6,3,false,3,6.1,7.5)
end

local function produce(plan)
    spine(plan,true)
    plan:space("void",-5,12,rear,core)
    for i=0,2 do
        venue(plan,"cell","cell",left+i*7.152,left+(i+1)*7.152,way.z2,front,nil,"front").seed = i+1
        door(plan,left+1.3+i*7.152,way.z2,false,1)
    end
    venue(plan,"video","video",3.576,right,way.z2,front)
    door(plan,5,way.z2,false,1,1.3)
    venue(plan,"master","master",12,right,rear,core)
    door(plan,12.8,core,false,-1)
    venue(plan,"lab","cell",left,-10.6,-3,way.z1,nil,"left")
    venue(plan,"lock","lock",-10.6,-8.2,-3,way.z1)
    venue(plan,"second","control",left,-11,rear,-3)
    venue(plan,"take","booth",-11,-5,rear,-3)
    door(plan,-12,way.z1,false,-1)
    door(plan,-14,-3,false,-1)
    door(plan,-9.4,way.z1,false,-1)
    door(plan,-9.4,-3,false,-1)
    door(plan,-11,-4.4,true,1)
    Tower.inner(plan,-11,-8,true,3,10.3,11.7)
    Tower.inner(plan,-5,-8.2,true,2.6,10.3,11.7)
end

local function rehearse(plan)
    spine(plan)
    venue(plan,"office","office",left,-3.576,way.z2,front,nil,"front left")
    venue(plan,"meeting","office",-3.576,3.576,way.z2,front,nil,"front")
    venue(plan,"decks","stage",3.576,right,way.z2,front,nil,"front right")
    venue(plan,"stage","stage",-5,12,rear,core)
    venue(plan,"workshop","plain",12,right,rear,core)
    venue(plan,"vinyl","cell",left,-8.2,-3,way.z1,nil,"left")
    venue(plan,"archive","plain",left,-5,rear,-3)
    door(plan,-5.2,way.z2,false,1)
    door(plan,-2,way.z2,false,1)
    door(plan,5,way.z2,false,1,1.2)
    door(plan,11,core,false,-1,1.3)
    door(plan,12.8,core,false,-1)
    door(plan,12,-8,true,1,1.3)
    door(plan,-12,way.z1,false,-1)
    door(plan,-12,-3,false,-1)
end

-- Two ateliers share a storey, their own stair leads to the other two.
local function ateliers(plan)
    local x1,x2,z1,z2 = -13.2,14.2,-9,11.4
    local n = plan.level
    local hall = plan:space("corridor",-8.2,10.1,way.z1,way.z2,nil,"hall")
    local well = plan:space("stair",-8.2,-5,-3,way.z1,nil,"hall")
    hall.look,well.look = Looks.landing,Looks.landing
    if n==4 then plan:flight(-6.6,way.z1,1,1.45,4.6,5) end
    local west,east = Looks.ateliers[n*2-7],Looks.ateliers[n*2-6]
    local a = Tower.flat(plan.building,plan,"g",507+n*5,{form="Atelier",
        {"living",x1,1,way.z2,z2,open="day",lit=true,look=west.day,scene=west.scene},
        {"kitchen",x1,-8.2,0,way.z2,open="day",lit=true,look=west.day,scene="kitchen"},
        {"hall",-9.8,-8.2,-4,0,look=west.night},
        {"bath",x1,-9.8,-4,0},
        {"bed",x1,-5,z1,-4,lit=true,look=west.night},
    })
    local b = Tower.flat(plan.building,plan,"g",529+n,{form="Atelier",
        {"living",1,x2,way.z2,z2,open="day",lit=true,look=east.day,scene=east.scene},
        {"kitchen",10.1,x2,0.1,way.z2,open="day",lit=true,look=east.day,scene="kitchen"},
        {"hall",10.1,11.5,-3.6,0.1,look=east.night},
        {"bath",11.5,x2,-3.6,0.1},
        {"bed",4.5,x2,z1,-3.6,lit=true,look=east.night},
    })
    plan:door(-3.6,way.z2,false,1,"flat",1).unit = a
    plan:door(-9,0,false,-1,"room").unit = a
    plan:door(-9.8,-2,true,-1,"room").unit = a
    plan:door(-9,-4,false,-1,"room").unit = a
    plan:door(4.6,way.z2,false,1,"flat",1).unit = b
    plan:door(10.8,0.1,false,-1,"room").unit = b
    local bath = plan:door(11.5,-1.8,true,1,"room")
    bath.unit,bath.hinge = b,-1
    plan:door(10.8,-3.6,false,-1,"room").unit = b
end

-- The loft takes the east end of the roof, its terrace the whole west end.
local function penthouse(plan)
    local x1,x2,z1,z2 = -5,14.2,-9,11.4
    plan:space("corridor",x1,10.1,way.z1,way.z2).look = Looks.landing
    local day,night = Looks.loft.day,Looks.loft.night
    local unit = Tower.flat(plan.building,plan,"r",531,{form="Loft",
        {"living",3,x2,way.z2,z2,open="day",lit=true,look=day,scene="loft"},
        {"kitchen",x1,3,way.z2,z2,open="day",lit=true,look=day,scene="island"},
        {"hall",10.1,x2,-3,way.z2,open="day",lit="right",look=day,scene="passage"},
        {"hall",x1,10.1,-3,core,open="day",look=day,scene="gallery"},
        {"study",x1,0.5,z1,-3,lit=true,look=night,scene="study"},
        {"bath",0.5,5,z1,-3},
        {"bed",5,x2,z1,-3,lit=true,look=night,scene="bedroom"},
        {"terrace",-13.2,x1,z1,z2,open="roof",scene="roof"},
    })
    plan:door(1.2,way.z2,false,1,"flat",1).unit = unit
    for _,x in ipairs({-1.5,2.5,12}) do plan:door(x,-3,false,-1,"room").unit = unit end
    for _,z in ipairs({-2.15,7.7}) do
        local d = plan:door(x1,z,true,z<0 and 1 or -1,"terrace",z<0 and 0.9 or 1.5)
        d.unit,d.wide,d.height = unit,z<0 and 1.1 or 2.2,z<0 and 2.4 or 3.6
    end
end

local plans = {[0]=ground,record,produce,rehearse,ateliers,ateliers,penthouse}

function Dredgeline.storey(b,plan,n)
    plan.building = b
    plans[n](plan)
end

local scenes = {}
for _,part in ipairs({"street","record","produce","rehearse","homes"}) do
    for name,scene in pairs(require("games.linden.klint.homes.studio.dredgeline."..part)) do scenes[name] = scene end
end
local fitout = require("games.linden.klint.homes.studio.fitout")(scenes)
Dredgeline.well,Dredgeline.sash = Looks.well,Looks.sash
Dredgeline.draw,Dredgeline.label,Dredgeline.number = Facade.draw,Facade.label,{1.97,0.215}
Dredgeline.decor,Dredgeline.fitout = fitout.decor,fitout.draw

return Dredgeline
