local F = require("games.linden.klint.kcpd.lobby.fittings")
local E = require("games.linden.klint.kcpd.equipment")
local Boards = require("games.linden.klint.fitout.boards")
local grey,green = 0x6c7a80,0x5f6d60

-- Every division leaves its own equipment along the wall of its office.
return function(b)
    b:part(E.rack,-7.4,0,16.1,0,{count=5,seed=1})
    E.filesSolid(b,-11.9,16.38,0,{count=4,color=grey})
    b:part(Boards.status,-11.9,0.33,16.1,0,{w=1.9,h=0.9,color=F.navy,seed=3})

    b:part(E.case,-8.6,0,24.1,0)
    E.filesSolid(b,-12.3,24.38,0,{count=3,color=green})
    b:part(E.bag,-12.5,1.3,24.38,10,0x4d5a48)

    b:part(E.traffic,12.7,0,24.5,0)
    b:solid(12.7,0.5,24.5,1.4,1,0.5)
    b:part(E.rack,7,0,24.1,0,{count=4,seed=2,helmet=0xdad8cd})
    b:part(Boards.status,10.3,0,24.1,0,{w=2,h=1.1,color=F.navy,seed=5})

    for i=0,1 do b:part(E.rack,6.9+i*3,0,32.1,0,{count=5,seed=i,helmet=0x2e3533}) end
    E.filesSolid(b,12.7,32.38,0,{count=3,color=grey,rows=3})
    for i=0,1 do b:part(E.bag,12.4+i*0.7,0.99,32.38,i*9-5,i==0 and F.navy or 0x3f4a3d) end

    E.filesSolid(b,12.1,39.38,0,{count=6,color=green})
    for i=0,1 do b:part(Boards.chart,6.3+i*0.85,0,39.1,0,{color=F.navy,seed=i+2}) end

    E.filesSolid(b,-7.4,15.62,180,{count=4,color=green})
    b:part(Boards.status,6.5,0,15.9,180,{w=2.4,h=1.2,color=F.navy,seed=8})
end
