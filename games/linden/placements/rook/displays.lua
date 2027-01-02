local Seats = require("games.linden.seats")
local Display = {}

function Display.cooler(site,x,beer)
    site:place("shop_kuehlregal_en",{x=x,z=-11.43,lift=0.01})
    for i=0,3 do
        local product = beer and i>1 and "kneipe_kaigold" or "shop_wasser"
        site:row(product,{x=x-0.6,z=-11.18,lift=0.37+i*0.38,count=11,dx=0.12})
    end
end

function Display.spirits(site,x)
    site:place("kneipe_regal",{x=x,z=-11.6,lift=0.01})
    for i=0,3 do
        local id = i%2==0 and "kneipe_kaigold" or "kneipe_roter_priel"
        site:row(id,{x=x-0.6,z=-11.55,lift=0.99+i*0.48,count=9,dx=0.15})
    end
end

function Display.coffee(site,x)
    site:place("baudi_markt_kaffeebar_en",{x=x,z=-11.36,lift=0.01})
    site:place("baudi_markt_siebtraeger",{x=x+0.12,z=-11.334,lift=1.03})
    site:place("kaffeemuehle",{x=x-0.63,z=-11.309,lift=1.03})
end

function Display.pastry(site,x)
    site:place("tortenvitrine",{x=x,z=-3,lift=0.94})
    for i=0,1 do
        site:row("croissant",{x=x-0.49,z=-2.94,lift=1.09+i*0.291,count=5,dx=0.245})
    end
end

function Display.bistro(site,x,z)
    site:place("bistrotisch",{x=x,z=z,lift=0.01})
    for side=-1,1,2 do
        site:place("bugholzstuhl",{x=x+side*Seats.chairOffset,z=z,yaw=-90*side,lift=0.01})
    end
    site:place("cappuccino",{x=x-0.31,z=z,lift=0.789})
    site:place("dessertteller",{x=x+0.23,z=z+0.08,lift=0.789})
    site:place("croissant",{x=x+0.23,z=z+0.08,lift=0.801,yaw=-18})
end

function Display.pizza(site,x,z)
    site:place("restaurant_brett",{x=x,z=z,lift=0.94,scale=0.9})
    site:place("pizzeria_moewenrot",{x=x,z=z,lift=0.979,yaw=13})
end

function Display.boxes(site,x,z,y)
    for i=0,3 do site:place("pizzeria_karton",{x=x,z=z,lift=y+i*0.058,yaw=i*3}) end
end

-- Keep the hot food station against the tiled wall, behind the cashier.
function Display.kitchen(site,x)
    for i,unit in ipairs({"spuele","herd","arbeitstisch"}) do
        site:place("restaurant_"..unit,{x=x+(i-2)*1.2,z=-11.43,lift=0.01})
    end
    site:place("restaurant_abzug",{x=x,z=-11.32,lift=2.06,scale=0.85})
    site:place("restaurant_topf",{x=x-0.22,z=-11.48,lift=0.971})
    site:place("restaurant_deckel",{x=x-0.22,z=-11.48,lift=1.166})
    site:row("restaurant_vorrat",{x=x+0.88,z=-11.27,lift=0.93,count=4,dx=0.23})
end

return Display
