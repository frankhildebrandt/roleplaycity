local M = require("games.linden.scenery.materials")
local Shelves = require("games.linden.klint.clubs.shelves")
local Bar = {}
local counters = {-2.3,-4.1}
local amber = 0x01d98a4c

function Bar.furnish(site)
    for i,z in ipairs(counters) do
        site:place("kneipe_tresen",{x=-4.12,z=z,yaw=90,lift=0.01})
        Shelves.fill(site,-6.55,z,Shelves.ruby[i])
    end
    site:row("kneipe_barhocker",{x=-3.16,z=-4.46,count=3,dz=1.26,yaw=-90,lift=0.01})
    site:place("kneipe_zapfanlage",{x=-4.28,z=-3.2,yaw=90,lift=1.066})
    site:place("kneipe_windlicht",{x=-4.28,z=-1.85,lift=1.066})
    site:place("kneipe_knabberschale",{x=-3.81,z=-3.2,lift=0.82})
    site:place("restaurant_glas",{x=-4.24,z=-4.6,lift=1.066,yaw=14})
    site:place("restaurant_glas",{x=-4.31,z=-4.5,lift=1.066,yaw=-9})
    site:place("restaurant_glas",{x=-4.28,z=-4.26,lift=1.066})
    site:place("kneipe_haengelampe",{x=-4.12,z=-3.2,lift=3.75})
end

function Bar.draw(k,p)
    local enamel = M.lacquer+p.brand.color
    k:box(-6.54,2.95,-3.2,0.64,0.2,3.61,enamel)
    for _,z in ipairs(counters) do
        k:box(-3.978,0.44,z,0.021,0.47,1.58,enamel)
        k:box(-6.21,2.89,z,0.03,0.04,1.68,amber)
    end
end

function Bar.lights(lamp)
    lamp(-4.12,2.61,-3.2,5.4,0xffa060,1.15)
end

return Bar
