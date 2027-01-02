local Display = require("games.linden.placements.rook.displays")
local Counters = {}

function Counters.pub(site,x)
    site:row("kneipe_tresen",{x=x-0.9,z=-8.05,count=2,dx=1.8,lift=0.01})
    site:row("kneipe_barhocker",{x=x-1.29,z=-7.15,count=3,dx=1.29,yaw=180,lift=0.01})
    site:place("kneipe_zapfanlage",{x=x,z=-8.213,lift=1.066})
    site:place("kneipe_pils",{x=x-1.26,z=-7.74,lift=0.82})
    site:place("kneipe_knabberschale",{x=x,z=-7.74,lift=0.82})
    site:place("kneipe_windlicht",{x=x+1.53,z=-8.171,lift=1.066})
    site:row("kneipe_wasserglas",{x=x+0.72,z=-8.19,lift=1.066,count=4,dx=0.144})
    site:row("kneipe_sanddorn",{x=x-1.41,z=-8.21,lift=1.066,count=3,dx=0.17})
    for s=-1,1,2 do Display.spirits(site,x+s*0.91) end
end

function Counters.cafe(site,x)
    site:row("tresenmodul",{x=x-3.2/3,z=-8.18,lift=0.01,count=2,dx=6.4/3})
    site:place("tortenvitrine",{x=x-1.12,z=-8.12,lift=1.09})
    site:row("beerentarte",{x=x-1.53,z=-8.07,lift=1.24,count=3,dx=0.41})
    site:row("croissant",{x=x-1.61,z=-8.02,lift=1.531,count=5,dx=0.245})
    site:place("klint_kasse",{x=x+0.14,z=-8.17,lift=1.09,yaw=-14})
    site:place("cappuccino",{x=x+1.05,z=-7.94,lift=1.09})
    site:place("cappuccino",{x=x+1.47,z=-7.97,lift=1.09,yaw=140})
    Display.coffee(site,x-0.92)
    site:place("restaurant_spuele",{x=x+0.84,z=-11.43,lift=0.01})
end

function Counters.diner(site)
    Display.kitchen(site,-4.1)
    for i=0,1 do
        local x = -4.95+i*2
        site:place("restaurant_passmodul",{x=x,z=-8.1,lift=0.01})
        site:place("restaurant_bruecke",{x=x,z=-8.1,lift=1.09})
        site:row("restaurant_waermelampe",{x=x-0.399,z=-8.1,lift=1.743,count=2,dx=0.798})
        site:row("restaurant_teller",{x=x-0.39,z=-8.14,lift=1.09,count=2,dx=0.78})
    end
    site:row("kneipe_barhocker",{x=-5.4,z=-7.11,lift=0.01,yaw=180,count=4,dx=0.97})
    site:place("baudi_markt_brotregal_en",{x=3.97,z=-11.43,lift=0.01})
end

return Counters
