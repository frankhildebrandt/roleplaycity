local M = require("games.linden.scenery.materials")
local Doors = require("games.linden.placements.schiebetueren")
local Furniture = require("games.linden.placements.polizei.moebel")
local Leaves = require("games.linden.klint.clubs.leaves")
local Dressing = {}
local stations = {-4.9,-2.95,-1,0.95}
local bulb = 0x01fff0dc

-- Performers dress behind the stage and walk around a screen into the wing.
function Dressing.furnish(site)
    Furniture.register(site.world)
    Doors.place(site,Leaves.of(site.world,"rubyrooms").office,{x=2.77,z=-20.6,yaw=90},-1.36)
    for _,x in ipairs(stations) do
        site:place("lichtflut_maske",{x=x,z=-23.12,lift=0.01})
        site:place("kneipe_barhocker",{x=x,z=-22.08,lift=0.01})
    end
    site:place("pizzeria_spinde",{x=-6.66,z=-22.36,yaw=90,lift=0.01})
    site:place("pizzeria_spinde",{x=-4.1,z=-19.21,yaw=180,lift=0.01})
    site:place("polizei_umkleidebank",{x=1.9,z=-19.22,lift=0.01})
    site:place("zweitfaden_kleider",{x=-1.3,z=-19.45,lift=0.01})
    site:place("mode_haus_spiegel",{x=2.84,z=-22.35,yaw=-90,lift=0.15})
end

-- A strip above the four mirrors gives neutral light to work by.
function Dressing.draw(k)
    k:box(-1.98,2.32,-23.42,7.7,0.09,0.12,M.iron+0x2b2c33)
    k:box(-1.98,2.32,-23.35,7.6,0.05,0.03,bulb)
    k:box(-1.9,0.02,-20.95,6.2,0.014,1.1,M.wear+0x4a2530)
end

function Dressing.lights(lamp)
    lamp(-1.9,2.3,-22.7,5.6,0xffe2c8,0.85)
    lamp(-5.2,2.9,-14.95,4.4,0xff8a58,0.35)
end

return Dressing
