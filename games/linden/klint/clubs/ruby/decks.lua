local M = require("games.linden.scenery.materials")
local Decks = {}
local brass,amber = M.lacquer+0xb98a4a,0x01ffbb76
-- The desk stands beside the cloakroom and looks straight down the hall to the stage.
local x,z = 4.85,-5.43

function Decks.furnish(site)
    local desk = site.world:group({x=site.x+x,z=site.z+z,yaw=180})
    desk:place("ton_mix",{yaw=180,lift=0.01})
    desk:row("moewenhof_plattenspieler",{x=-1.42,z=-0.09,count=2,dx=2.84,yaw=180,lift=0.86})
end

function Decks.solids(solid)
    for s=-1,1,2 do solid(x+s*1.42,z,0.84,0.86,0.86) end
end

function Decks.draw(k)
    local desk = k:at(x,0,z,180)
    for s=-1,1,2 do
        local u = s*1.42
        desk:bevel(u,0.42,0,0.78,0.82,0.81,M.planks+0x3c1d1b,0.035)
        desk:bevel(u,0.84,0,0.84,0.04,0.86,brass,0.043,0.008,true)
        desk:box(u,0.72,0.42,0.73,0.026,0.03,amber)
    end
end

function Decks.lights(lamp)
    lamp(4.85,2.5,-5.6,2.8,0xff5c68,0.4)
end

return Decks
