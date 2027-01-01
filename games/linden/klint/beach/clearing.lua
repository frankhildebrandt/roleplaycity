local Path = require("games.linden.klint.beach.path")
local Grounds = require("games.linden.klint.beach.grounds")
local Site = require("games.linden.klint.beach.site")
local Tides = require("games.linden.klint.tides.grounds")
local Life = require("games.linden.klint.beach.life")
local Saltlight = require("games.linden.klint.saltlight.grounds")
local abs = math.abs

-- Keep boards, furniture and the raked sand from the loungers to the water free of rocks, trees and grass.
return function(x,z,radius)
    if not Grounds.near(x,z) then return false end
    if Tides.taken(x,z,radius) or Saltlight.taken(x,z,radius) or Life.taken(x,z,radius) then return true end
    if Path.nearest(x,z)<radius+0.15 then return true end
    if abs(x-Grounds.x)<27+radius and z>12995-radius and z<13030+radius then return true end
    for _,p in ipairs(Site.pines) do
        if (x-p[1])^2+(z-p[2])^2<(radius+0.6)^2 then return true end
    end
    return false
end
