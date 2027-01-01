-- Every car on the island can be driven. Lots and dealers show a few real ones, all other bays stay free.
local Sites = require("games.linden.klint.motors.sites")
local kinds = {compact=2,sedan=3,wagon=4,suv=5,pickup=6,minivan=7,truck=8,roadster=10,cabrio=11,moped=14,motorbike=15,supersport=16}
local list = {}

local function park(kind,x,z,yaw,paint)
    list[#list+1] = {x=x,z=z,yaw=(yaw+180)%360-180,kind=kinds[kind],marked=true,display=paint and {paint=paint,accent=0x26373e}}
end

park("compact",35.6,13047,0,0xd7d1b4)
park("wagon",43.7,13047,0,0x39464d)
park("pickup",166,13021,180,0x867c6d)
park("minivan",-121.8,13047,0,0x939793)

-- Offers of the dealers, in the frame of each yard with the turn of the car.
local offers = {
    new={{"sedan",30,-3.5,76,0x617988},{"suv",-30,-3.5,-76,0xd7d1b4}},
    used={{"compact",-9.17,-6.34,171,0xb33e29},{"wagon",5.81,-6.34,189,0x538679},{"minivan",12.53,-6.34,189,0xc17a36}},
    tires={{"suv",30,-7.6,76,0x393e53}},
    tuner={{"sedan",30,-3.5,76,0x258693},{"compact",30,-7.6,76,0xf28330}},
    cycles={{"motorbike",4,-10.7,204,0xb33e29},{"motorbike",-5.75,-10.7,156,0x26373e},{"moped",7.5,-10.7,204,0x538679}},
    classic={{"roadster",30,-5,76,0x8f1f2b},{"cabrio",-30,-5,-76,0xd7d1b4},{"supersport",-30,-9.1,-76,0x24506b}},
    recovery={{"pickup",-30,-3.5,-76,0xeeeecc}},
    salvage={{"pickup",6.5,-8,0,0xb0783b}},
}
for _,p in ipairs(Sites) do
    for _,car in ipairs(offers[p.kind]) do
        local x,z = Sites.point(p,car[2],car[3])
        park(car[1],x,z,p.turn+car[4],car[5])
    end
end

-- Two trucks wait at the docks of Bulkhead Freight. They follow at the end, so the cars above keep their network IDs.
park("truck",131.2,12979.6,90,0x5b1f2a)
park("truck",131.2,12989,90,0xd8cdb6)

-- The machines on the boards of Highside Cycles, front wheels towards the counter.
for _,p in ipairs(Sites) do
    if p.kind=="cycles" then
        for _,bike in ipairs({{"motorbike",7.3,0xd9a21f},{"motorbike",9.7,0x1d2328},{"moped",12.1,0xb33e29}}) do
            local x,z = Sites.point(p,bike[2],-15.7)
            park(bike[1],x,z,p.turn+24,bike[3])
        end
    end
end

return list
