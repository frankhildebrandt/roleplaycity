local restaurant = require("games.linden.placements.restaurant")
local floor = 0.01
local top = floor + 0.771

local function bouquet(site, x, z, y)
    site:place("restaurant_vase", {x=x, z=z, lift=y})
    site:place("restaurant_strandflieder", {x=x, z=z, lift=y+0.142, scale=0.324})
end

local function setting(group, x, side, depth)
    local z, yaw = side*depth, side == 1 and 0 or 180
    local linen = top+0.0034
    group:place("restaurant_tischset", {x=x, z=z, yaw=yaw, lift=top})
    group:place("restaurant_teller", {x=x, z=z, yaw=yaw, lift=linen})
    group:place("restaurant_serviette", {x=x, z=z, yaw=yaw, lift=linen+0.011})
    group:place("restaurant_gabel", {x=x-side*0.197, z=z, yaw=yaw, lift=linen})
    group:place("restaurant_messer", {x=x+side*0.178, z=z, yaw=yaw, lift=linen})
    group:place("restaurant_loeffel", {x=x+side*0.229, z=z, yaw=yaw, lift=linen})
    group:place("restaurant_glas", {x=x+side*0.182, z=z-side*0.238, lift=top})
end

-- A booth faces the aisle. The smaller tables have a single chair on either side.
local function dining(site, x, z, yaw)
    local id = yaw and "restaurant_tisch" or "restaurant_rundtisch"
    local item = site:place(id, {x=x, z=z, yaw=yaw, lift=floor})
    local group = site.world:group({x=item.x, z=item.z, yaw=math.deg(item.yaw)})
    if yaw then group:place("restaurant_bank", {z=0.99, yaw=180, lift=floor}) end
    for side = -1, 1, 2 do
        for _, u in ipairs(yaw and {-0.46,0.46} or {0}) do
            if not yaw or side < 0 then
                group:place("restaurant_stuhl", {
                    x=u, z=side*(yaw and 0.86 or 0.99), yaw=side==1 and 180 or 0, lift=floor,
                })
            end
            setting(group,u,side,yaw and 0.29 or 0.326)
        end
    end
    group:place("restaurant_pendel", {lift=2.31})
    bouquet(group, yaw and -0.115 or -0.33, 0, top)
    group:place("pizzeria_kerze", {x=yaw and 0.115 or 0.33, lift=top})
end

local function reception(site)
    local y = floor+1.091
    site:place("restaurant_empfang", {x=-3, z=-3, lift=floor})
    site:place("autohaus_terminal", {x=-3, z=-3.115, lift=y})
    site:place("shop_kartenleser", {x=-3, z=-2.795, yaw=-9, lift=y})
    site:place("restaurant_klingel", {x=-2.54, z=-2.87, lift=y})
    bouquet(site,-3.49,-3.06,y)
end

local function sideboard(site,x)
    site:place("restaurant_anrichte", {x=x, z=-9.56, lift=floor})
    site:row("restaurant_flasche", {x=x-0.8, z=-9.53, lift=floor+2.158, count=8, dx=0.213})
    site:row("restaurant_krug", {x=x-0.72, z=-9.52, lift=floor+1.596, count=2, dx=0.34})
    site:row("restaurant_glas", {x=x, z=-9.5, lift=floor+1.596, count=6, dx=0.152})
    for i=0,4 do site:place("restaurant_teller", {x=x-0.55, z=-9.42, lift=floor+1.018+i*0.016}) end
end

local function kitchen(site)
    local units = {"spuelmaschine","spuele","arbeitstisch","herd","herd","arbeitstisch","arbeitstisch","ofen"}
    local prep = site.world:group({x=site.x,z=site.z-2.28})
    for i, unit in ipairs(units) do
        prep:place("restaurant_"..unit, {x=(i-4.5)*1.2, z=-11.49, lift=floor})
    end
    prep:place("restaurant_abzug", {z=-11.397, lift=2.153, scale=0.8})
    prep:place("restaurant_topf", {x=-0.87, z=-11.64, lift=floor+0.961})
    prep:place("restaurant_deckel", {x=-0.87, z=-11.64, lift=floor+1.156})
    prep:place("restaurant_pfanne", {x=0.31, z=-11.24, yaw=22, lift=floor+0.961})
    prep:place("restaurant_brett", {x=1.77, z=-11.36, lift=floor+0.92})
    prep:place("restaurant_kochmesser", {x=1.81, z=-11.26, yaw=-5, lift=floor+0.963})
    prep:row("restaurant_zitrone", {x=1.58, z=-11.43, lift=floor+0.963, count=3, dx=0.13})
    for s=-1,1,2 do
        prep:place("restaurant_bord", {x=s*2.52, z=-11.71, lift=1.56})
        prep:row("restaurant_vorrat", {x=s*2.52-0.81, z=-11.71, lift=1.8985, count=7, dx=0.263})
    end
    sideboard(site,5.68)
    site:place("restaurant_kuehlschrank",{x=8.43,z=-12.1,yaw=-90,lift=floor})
    site:place("restaurant_kuehlschrank",{x=8.43,z=-13.3,yaw=-90,lift=floor})
    for x=-2,2,2 do
        site:place("restaurant_passmodul", {x=x, z=-9.83, lift=floor})
        site:place("restaurant_bruecke", {x=x, z=-9.83, lift=floor+1.08})
        site:row("restaurant_waermelampe", {x=x-0.399, z=-9.83, lift=floor+1.733, count=2, dx=0.798})
    end
    for _, x in ipairs({-2.399,-1.601,0.399}) do
        site:place("restaurant_teller", {x=x, z=-9.72, lift=floor+1.08})
        site:place("restaurant_dorsch", {x=x, z=-9.72, lift=floor+1.091, yaw=x*71})
    end
    site:place("restaurant_klingel", {x=2.39, z=-9.61, lift=floor+1.08})
end

return function(objects, origin)
    restaurant(objects)
    local site = objects:group(origin)
    reception(site)
    for s=-1,1,2 do
        for _, z in ipairs({-1.77,-4.52,-7.27}) do dining(site,s*5.51,z,s*90) end
        dining(site,s*2.47,-6.31)
        site:place("restaurant_panorama", {x=s*6.92, z=-4.52, yaw=-90*s, lift=1.43})
    end
    dining(site,2.47,-2.18)
    kitchen(site)
    local rooms = require("games.linden.klint.houses.morrow")
    local doors = require("games.linden.placements.schiebetueren")
    for _,r in ipairs(rooms.rooms) do
        doors.place(site,"restaurant_schiebetuer",{x=r.entry,z=rooms.doors+0.16,lift=floor},-1.24)
    end
    require("games.linden.placements.morrow_rooms")(site)
end
