local stock = require("games.linden.placements.shop_stock")
local furnishRooms = require("games.linden.placements.shop_rooms")
local Rooms = require("games.linden.klint.houses.rook_rooms")
local Display = require("games.linden.placements.rook.displays")
local layouts = {}

-- Keep the door axis open. The register is on the inner half of the two modules.
-- The conveyor covers the left end of a module, 13 mm above the top. It carries the bags or the register.
local function checkout(site,till)
    local side = till/3
    local register,bags = 0.94,0.953
    if side<0 then register,bags = bags,register end
    site:place("lindwurm_matte",{z=-0.75,lift=0.011})
    site:place("shop_korbstation",{x=-side*1.85,z=-0.83,lift=0.01})
    site:place("shop_warenkorb",{x=-side*1.85,z=-0.83,lift=0.57})
    site:row("shop_kassenmodul",{x=side*2.43,z=-3,lift=0.01,count=2,dx=side*2.22})
    site:place("klint_kasse",{x=till+0.05,z=-3.105,lift=register})
    site:place("mode_salon_kartenleser",{x=till+0.14,z=-2.766,lift=register,yaw=-12})
    site:place("shop_papiertuete",{x=side>0 and 2.19 or -1.91,z=-3.1,lift=bags,yaw=8})
end

function layouts.rookslate(site)
    Display.cooler(site,-5.75)
    Display.pastry(site,-4.65)
    Display.coffee(site,-3.6)
    Display.bistro(site,3.8,-2.62)
    site:place("baudi_markt_brotregal_en",{x=3.9,z=-11.43,lift=0.01})
    site:place("baudi_markt_brottheke_en",{x=3.9,z=-8,lift=0.01})
    site:place("baudi_markt_baguettekorb_en",{x=6.28,z=-7.55,lift=0.01,yaw=22})
    site:place("klint_bild_viadukt",{x=6.93,z=-3.48,lift=1.62,yaw=-90})
    for i=0,2 do
        local bay = site:place("shop_regalfeld",{x=-6.51,z=-6-i*1.2,yaw=90,lift=0.01})
        stock.fill(site.world,bay,{{"kaffee","tee"},{"muesli","muesli"},{"kakao","tee"},{"konfituere","kaffee"}})
    end
end

function layouts.rookmist(site)
    stock.produce(site,-3.85,-2.65)
    Display.cooler(site,-1.92)
    site:place("klint_bild_reede",{x=-6.93,z=-4.76,lift=1.62,yaw=90})
    site:place("baudi_markt_brotregal_en",{x=3.89,z=-11.43,lift=0.01})
    site:place("baudi_markt_brottheke_en",{x=6.17,z=-7,yaw=-90,lift=0.01})
    site:row("baudi_haus_kartons",{x=-5.87,z=-11,yaw=90,lift=0.01,count=3,dx=0.89})
    site:row("baudi_markt_baguettekorb_en",{x=-4.61,z=-6.4,lift=0.01,count=2,dx=0.77})
end

function layouts.rookpress(site)
    Display.pizza(site,-4,-3)
    Display.boxes(site,-5.11,-3,0.953)
    site:place("restaurant_spuele",{x=-5.48,z=-11.43,lift=0.01})
    site:row("restaurant_ofen",{x=-4.28,z=-11.43,lift=0.01,count=2,dx=1.2})
    Display.cooler(site,1.92)
    Display.cooler(site,3.48,true)
    site:row("restaurant_arbeitstisch",{x=-5.56,z=-7,lift=0.01,count=4,dx=1.2})
    site:place("pizzeria_teiglinge",{x=-5.56,z=-7,lift=0.93})
    site:place("pizzeria_zutaten",{x=-4.36,z=-7,lift=0.93})
    site:place("pizzeria_basilikum",{x=-3.51,z=-6.86,lift=0.93})
    Display.boxes(site,-2.2,-7,0.93)
    for _,z in ipairs({-2.8,-6.9}) do
        site:place("kneipe_fasstisch",{x=4.4,z=z,lift=0.01})
        site:place("kneipe_kaigold",{x=4.13,z=z-0.09,lift=0.786})
        Display.boxes(site,4.52,z,0.786)
    end
end

function layouts.rookcrown(site)
    Display.cooler(site,5.63)
    Display.pastry(site,4.65)
    Display.coffee(site,3.4)
    Display.bistro(site,-3.85,-2.36)
    Display.bistro(site,-4.69,-6.08)
    Display.bistro(site,3.51,-6.3)
    stock.produce(site,-3.82,-10.93)
    site:place("klint_bild_horizont",{x=-6.93,z=-4.32,lift=1.6,yaw=90})
    site:place("shop_plakat_kaffee",{x=6.93,z=-6.3,lift=1.37,yaw=-90})
    site:place("krankenhaus_gruenpflanze",{x=6.15,z=-9.62,lift=0.01})
end

function layouts.rookash(site)
    stock.produce(site,3.94,-2.44)
    stock.produce(site,3.94,-5.14)
    Display.kitchen(site,-3.94)
    Display.cooler(site,1.92)
    site:place("baudi_markt_brotregal_en",{x=4.83,z=-11.43,lift=0.01})
    site:place("baudi_markt_baguettekorb_en",{x=6.31,z=-9.73,lift=0.01,yaw=-14})
    site:row("restaurant_arbeitstisch",{x=-5.16,z=-7.31,lift=0.01,count=3,dx=1.2})
    site:place("restaurant_brett",{x=-4,z=-7.28,lift=0.93})
    site:row("restaurant_zitrone",{x=-4.17,z=-7.28,lift=0.973,count=3,dx=0.12})
    site:place("restaurant_krug",{x=-2.73,z=-7.41,lift=0.93})
    site:place("restaurant_topf",{x=-4.51,z=-3,lift=0.94})
    site:row("shop_papiertuete",{x=-5.32,z=-3,lift=0.94,count=2,dx=0.33})
end

function layouts.rookspindle(site)
    Display.spirits(site,3.66)
    Display.spirits(site,5.47)
    Display.cooler(site,1.92,true)
    Display.cooler(site,-1.92)
    site:place("baudi_markt_brottheke_en",{x=-4.12,z=-2.65,lift=0.01})
    site:place("baudi_markt_brotregal_en",{x=-4.83,z=-11.43,lift=0.01})
    site:row("kneipe_kaigold",{x=4.14,z=-3,lift=0.94,count=4,dx=0.14})
    site:row("kneipe_roter_priel",{x=4.84,z=-3,lift=0.94,count=3,dx=0.18})
    for side=-1,1,2 do
        site:place("kneipe_fasstisch",{x=side*3.47,z=-6.96,lift=0.01})
        site:row("kneipe_kaigold",{x=side*3.47-0.24,z=-6.96,lift=0.786,count=4,dx=0.16})
    end
end

return function(objects,branch)
    local site = objects:group(branch.origin)
    checkout(site,branch.till)
    layouts[branch.id](site)
    furnishRooms(site,nil,Rooms.seam,true)
end
