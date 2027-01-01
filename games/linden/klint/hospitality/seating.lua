local Seats = require("games.linden.seats")
local Seating = {}

function Seating.bistro(site,x,z,tea)
    site:place("bistrotisch",{x=x,z=z,lift=0.01})
    for s=-1,1,2 do
        site:place("bugholzstuhl",{x=x+s*Seats.chairOffset,z=z,yaw=-90*s,lift=0.01})
    end
    site:place("cappuccino",{x=x-0.31,z=z,lift=0.789})
    site:place("dessertteller",{x=x+0.21,z=z+0.1,lift=0.789})
    site:place(tea and "beerentarte" or "croissant",{x=x+0.21,z=z+0.1,lift=0.801,yaw=-13})
    if tea then
        site:place("blumenvase",{x=x+0.06,z=z-0.26,lift=0.789})
        site:place("tulpen",{x=x+0.06,z=z-0.26,lift=0.873})
    end
end

function Seating.booth(site,x,z,diner)
    site:place(diner and "restaurant_tisch" or "kneipe_stammtisch",{x=x,z=z,lift=0.01})
    for s=-1,1,2 do
        site:place(diner and "restaurant_bank" or "kneipe_polsterbank",
            {x=x,z=z+s,yaw=s>0 and 180 or 0,lift=0.01})
        if diner then
            site:place("restaurant_teller",{x=x+s*0.46,z=z+s*0.26,lift=0.781})
            site:place("restaurant_serviette",{x=x+s*0.46,z=z+s*0.26,lift=0.792})
            site:place("restaurant_glas",{x=x+s*0.73,z=z-s*0.1,lift=0.781})
        else
            site:place("kneipe_bierdeckel",{x=x+s*0.54,z=z+s*0.22,lift=0.786})
            site:place("kneipe_pils",{x=x+s*0.54,z=z+s*0.22,lift=0.79})
        end
    end
    site:place(diner and "restaurant_menue" or "kneipe_windlicht",{x=x,z=z,lift=diner and 0.781 or 0.786})
end

function Seating.barrel(site,x,z)
    site:place("kneipe_fasstisch",{x=x,z=z,lift=0.01})
    site:place("kneipe_windlicht",{x=x,z=z-0.11,lift=0.786})
    for s=-1,1,2 do
        site:place("kneipe_barhocker",{x=x+s*0.914,z=z,yaw=-90*s,lift=0.01})
        site:place("kneipe_kaigold",{x=x+s*0.26,z=z+0.08,lift=0.786})
    end
end

-- Drinks on a standing table. Its foot and top belong to the room design.
function Seating.drinks(site,x,z)
    site:place("kneipe_windlicht",{x=x,z=z-0.1,lift=1.12})
    site:place("kneipe_kaigold",{x=x+0.2,z=z+0.08,lift=1.12})
    site:place("kneipe_wasserglas_benutzt",{x=x-0.18,z=z+0.1,lift=1.12})
end

function Seating.dining(site,x,z)
    site:place("restaurant_rundtisch",{x=x,z=z,lift=0.01})
    for s=-1,1,2 do
        site:place("restaurant_stuhl",{x=x,z=z+s*0.99,yaw=s>0 and 180 or 0,lift=0.01})
        site:place("restaurant_glas",{x=x+s*0.26,z=z+s*0.29,lift=0.781})
    end
    site:place("restaurant_vase",{x=x,z=z,lift=0.781})
    site:place("restaurant_strandflieder",{x=x,z=z,lift=0.923,scale=0.324})
end

return Seating
