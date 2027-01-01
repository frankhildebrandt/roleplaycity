local P = "games.linden.klint.motors.highside."
local Bench,Ceiling,Counter,Floor = require(P.."bench"),require(P.."ceiling"),require(P.."counter"),require(P.."floor")
local Gear,Lounge,Machine,Parts = require(P.."gear"),require(P.."lounge"),require(P.."machine"),require(P.."parts")
local Dyno,Tyres,Walls,Lift,screen = require(P.."dyno"),require(P.."tyres"),require(P.."walls"),require(P.."lift"),require(P.."screen")
local Hoists = require(P.."hoists")
local Garage = require("games.linden.scenery.traces.models.garage")
local side = 23.8

-- Draw a model whose front looks along local +Z at a turn in degrees. Nothing of it is left from afar.
local function stand(k,x,z,turn,y,draw,...)
    if k.detail<=1 then draw(k:at(x,y,z,turn),...) end
end

local function set(b,x,z,turn,draw,...)
    b:part(stand,x,z,turn,0,draw,...)
end

local function hang(b,x,y,z,turn,draw,...)
    b:part(stand,x,z,turn,y,draw,...)
end

-- The place of a lift with its mat, work light and hose reel. What moves is drawn by hoist_view.lua.
-- Its solid is as high as a raised machine, so nobody climbs onto it at any height.
local function job(b,p)
    local control = Hoists.control
    set(b,p.x,p.z,p.turn,function(k)
        Floor.mat(k:at(-1.1,0,0),0.9,1.9)
        Lift.base(k,control.x,control.z)
        Ceiling.tube(k:at(0.75,0,0,90),3.3,1.9)
        Ceiling.reel(k)
    end)
    local x,z = Hoists.point(p,0,0.175)
    b:solid(x,1.3,z,0.86,2.6,2.75,p.turn)
    x,z = Hoists.point(p,control.x,control.z)
    b:solid(x,0.58,z,0.2,1.16,0.2,p.turn)
    b:light(p.x,3,p.z,5,0xfff1dc,1.1)
end

local function workshop(b,rear)
    set(b,-7.85,-20.9,0,Floor.workshop,11.4,14.6)
    for _,p in ipairs(Hoists) do job(b,p) end
    set(b,-11.9,-16.9,40,Machine.wheel,0,0.345,0,0,true)
    set(b,-10.5,-19.3,10,Garage.auffangwanne)
    set(b,-12.2,-20.2,-35,Garage.oelkanister)
    set(b,-9.7,-26.3,204,function(k) Parts.stand(k) Machine.engine(k,0.482,0xd9561f) end)
    b:solid(-9.7,0.6,-26.3,0.66,1.2,0.84,24)
    b:prop("asphalt_werkzeugwagen",-8.5,-19.9,26)
    b:prop("asphalt_nusskasten",-8.45,-19.95,18,0.955)

    local width = Bench.width(7)
    set(b,-9.9,rear,0,Bench.draw,7)
    b:solid(-9.9,1.2,rear+0.36,width,2.4,0.76)
    b:light(-9.3,2.2,rear+0.6,4.4,0xfff1d8,1)
    hang(b,-7.4,3.1,rear,0,function(k)
        for i,color in ipairs({0x2a3034,0xb9c2c4,0xb88a45}) do Parts.exhaust(k,0,(i-1)*0.34,0.1,color) end
    end)
    hang(b,-11.1,2.6,rear+0.34,90,function(k) Machine.frame(k,0,0,0xd9561f) end)
    for i=0,2 do hang(b,-9.5+i*0.5,3.3+i%2*0.2,rear,0,Parts.disc,0,0,0.05,0.2-i*0.02,i==1) end
    screen(b,-2.05,-16.6,5.6)
    screen(b,-2.05,-25.9,5)
end

local function tyres(b,rear)
    set(b,-side,-17.1,90,Tyres.rack,4.6)
    b:solid(-side+0.33,1.35,-17.1,0.66,2.7,4.7)
    set(b,-22.7,-21.5,76,Tyres.changer)
    b:solid(-22.7,0.95,-21.5,0.76,1.9,1,76)
    set(b,-23.3,-23.8,90,Tyres.balancer)
    b:solid(-23.2,0.85,-23.8,0.9,1.7,0.8)
    for i,p in ipairs({{-22.9,-25.7,5},{-23.35,-26.4,3}}) do
        set(b,p[1],p[2],i*40,Tyres.pile,p[3])
        b:solid(p[1],p[3]*0.086,p[2],0.64,p[3]*0.172,0.64)
    end
    set(b,-side,-28.4,90,Parts.shelf)
    b:solid(-side+0.16,1.55,-28.4,0.34,1.1,1.7)
    set(b,-21.6,rear+2.45,0,function(k)
        Dyno.draw(k)
        Machine.draw(k,0.185,0,0x26323a,0xff6b2c)
    end)
    b:solid(-21.6,0.7,rear+2.45,1.5,1.4,2.9)
    b:solid(-21.6,0.5,rear+0.53,0.9,1,0.5)
    for _,z in ipairs({-18,-24.5,rear+3.4}) do b:light(-22,3.6,z,5.4,0xe9f2f4,0.9) end
end

-- The machines on the boards can be ridden, see klint/parked.lua.
local function shop(b,rear)
    set(b,7.8,-17.7,0,Floor.show,11.2,7.4)
    hang(b,5.4,3.45,-18.9,72,Ceiling.wheelie)
    set(b,8,-21.6,0,Ceiling.track,4.3,8)
    set(b,6.6,-25.2,0,Counter.draw)
    b:solid(6.6,Counter.height/2,-25.2,Counter.width,Counter.height,0.84)
    b:prop("autohaus_terminal",7.5,-25.25,0,Counter.height+0.006)
    b:prop("autohaus_schluessel",6.45,-25.1,14,Counter.height+0.006)
    b:prop("polizei_drehstuhl",7.1,-26.5,200)

    set(b,9.9,rear,0,Gear.wall,7)
    b:solid(9.9,1.4,rear+0.19,7,2.8,0.38)
    set(b,9.9,rear+1.9,180,Ceiling.track,4,6)
    set(b,9.4,-29.9,0,Gear.rail,3.4,{
        {0x1d2023,0xd9561f},{0x5c3524,0x3a2318},{0x23272b,0xe9e0cc},{0x7d2a22,0x1d2023},{0x1d2023,0x2f5d73},
        {0x40464b,0xd9a21f},{0x5c3524,0xe9e0cc},{0x1d2023,0x40464b},{0x2b3a46,0xd9561f},{0x23272b,0x7d2a22},{0x6a4a30,0x23272b},
    })
    b:solid(9.4,0.9,-29.9,3.4,1.8,0.6)
    set(b,12.5,-22.9,-32,Gear.suit,0x1d2023,0xd9561f)
    b:solid(12.5,1,-22.9,0.8,2,0.8)
    b:light(5.6,4.9,-16.6,6,0xffe9cc,1)
    b:light(10.4,3.9,-17.4,6.4,0xffe9cc,1)
    b:light(6.6,3.4,-24,4.6,0xffe2bd,0.9)
    for s=-1,1,2 do b:light(9.9+s*1.9,3.1,rear+1.3,4.6,0xffe9cc,1) end
end

local function lounge(b)
    b:prop("klint_teppich_flint",21.9,-18,90)
    b:prop("moewenhof_sofa",23.15,-18,-90)
    set(b,21.95,-18,12,Lounge.table)
    b:solid(21.95,0.2,-18,0.8,0.4,0.8)
    for s=-1,1,2 do b:prop("klint_wohn_sessel",20.75,-18+s*0.85,90-s*14) end
    hang(b,side,1.95,-18,-90,Lounge.relics,2.9)
    b:prop("asphalt_reifensitz",22.9,-15.5,-60)
    b:prop("krankenhaus_gruenpflanze",23.2,-14.1)
    b:prop("polizei_wanduhr",side+0.01,-20.5,-90,1.9)

    set(b,side,-22.7,-90,Lounge.bar,2.4)
    b:solid(side-0.32,0.9,-22.7,0.64,1.8,2.4)
    b:prop("polizei_kaffeeautomat",side-0.34,-23.2,-90,Lounge.counter)
    b:prop("polizei_kuehlschrank",side-0.4,-24.4,-90)
    set(b,side,-29.4,-90,Lounge.stores,4.4)
    b:solid(side-0.34,1.2,-29.4,0.7,2.4,4.4)
    b:light(22.4,2.9,-18,5,0xffd9a8,0.95)
    b:light(22.6,2.8,-22.9,4,0xffd9a8,0.8)
    b:light(21.9,3.6,-29.2,5,0xe9f2f4,0.8)
end

-- Lower walls all around, the sign above the tyres and wheels between the bench and the test stand.
local function walls(b,rear)
    for s=-1,1,2 do
        set(b,s*(side+0.04),-23.5,-s*90,Walls.dado,20.6)
        set(b,s*14.74,rear-0.04,0,Walls.dado,18.1)
    end
    hang(b,-side-0.03,4.2,-22.6,90,Walls.mural)
    hang(b,-16.9,2.3,rear,0,Walls.wheels,3)
    set(b,15.2,rear+0.5,0,Walls.compressor)
    b:solid(15.2,0.5,rear+0.5,1.2,1,0.5)
    b:prop("baudi_haus_loescher",5.9,rear+0.3)
end

-- Workshop behind the left windows, shop behind the right ones. The lanes at both gates stay open.
return function(b,p)
    local rear = p.front-20.8
    walls(b,rear)
    workshop(b,rear)
    tyres(b,rear)
    shop(b,rear)
    lounge(b)
    set(b,0,-23.1,0,Ceiling.duct,5.5,46)
    b:prop("asphalt_plakate",0,rear+0.23,0,3.9)
end
