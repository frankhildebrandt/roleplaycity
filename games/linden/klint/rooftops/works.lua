local top = require("games.linden.klint.rooftops")
local M = require("games.linden.scenery.materials")
local look = {wall=M.iron+0x6c7476,trim=M.iron+0x848a8b}

-- Long public halls: dark felt that swallows the light of the lamps below it, acrylic domes and ducts around the machines
-- that stand there already. The frame of the part lies in the middle of the roof.
return function(k,w,d,y,seed,blocked)
    top(k,{x=0,z=0,w=w,d=d},y,"works",seed,look,blocked)
end
