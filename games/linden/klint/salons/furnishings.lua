local Furniture = require("games.linden.placements.polizei.moebel")
local C = require("games.linden.klint.salons.cellar")

local function suite(group,s)
    local w = s.half
    Furniture.desk(group,-4.55,-11.35,0)
    group:place("shop_pinnwand",{x=-4.5,z=-11.99,lift=1.08})
    group:place("polizei_wanduhr",{x=-2.79,z=-11.99,lift=1.58})
    group:place("polizei_regal",{x=-w+0.29,z=-9.56,yaw=90})
    for i=0,3 do
        group:row("polizei_ordner",{x=-w+0.3,z=-9.02,dx=0,dz=-0.102,count=9-i,yaw=90,lift=0.2+i*0.42})
    end
    group:place("polizei_wc",{x=w-0.8,z=-11.56})
    group:place("polizei_papierhalter",{x=w-0.045,z=-11.23,yaw=-90,lift=0.64})
    group:place("polizei_waschbecken",{x=3.79,z=-11.72})
    group:place("polizei_spiegel",{x=3.79,z=-11.99,lift=1.18,scale=0.88})
    group:place("krankenhaus_spender",{x=4.36,z=-11.99,lift=1.33})
    group:place("motel_handtuchhalter",{x=2.8,z=-10.89,yaw=90,lift=1.38})
    group:place("autohaus_treteimer",{x=3.08,z=-11.62})
    group:place("friseur_wcschild",{x=4.04,z=-8.39,lift=2.06,scale=0.72})
end

local function welcome(group)
    group:place("friseur_empfang",{x=3.9,z=-2.15})
    group:place("friseur_kasse",{x=3.25,z=-2.26,lift=1.04})
    group:place("friseur_terminal",{x=3.15,z=-1.91,lift=1.04,yaw=-17})
    group:place("friseur_terminbuch",{x=4.14,z=-2.15,lift=1.04,yaw=169})
    group:place("restaurant_klingel",{x=4.98,z=-2.02,lift=1.04})
    group:place("krankenhaus_gruenpflanze",{x=6.14,z=-1.08})
end

local function lounge(group)
    group:place("friseur_wartebank",{x=-6.38,z=-2.12,yaw=90})
    group:place("friseur_couchtisch",{x=-4.68,z=-2.16})
    group:place("krankenhaus_zeitschrift",{x=-4.78,z=-2.15,lift=0.484,yaw=-33})
    group:place("polizei_becher",{x=-4.4,z=-1.97,lift=0.484})
end

local function hair(group,s)
    lounge(group)
    for i,id in ipairs({"friseur_schnitt","friseur_farbe","friseur_bart"}) do
        group:place(id,{x=-6.99,z=-0.46-i*0.83,yaw=90,lift=1.37,scale=0.73})
    end
    for side=-1,1,2 do
        local yaw = -90*side
        for i,z in ipairs({-4.62,-6.84}) do
            if s.id=="slatecuts" and side==1 and i==1 then
                group:place("friseur_regal",{x=6.86,z=z,yaw=yaw})
                for n=1,4 do
                    group:place(n%2==0 and "friseur_tuecher" or "friseur_pflege",
                        {x=6.61,z=z,yaw=yaw,lift=0.266+n*0.38})
                end
            else
                group:place("friseur_stuhl",{x=side*5.12,z=z,yaw=-yaw})
                group:place("friseur_konsole",{x=side*6.93,z=z,yaw=yaw})
                group:place("friseur_spiegel",{x=side*6.99,z=z,yaw=yaw,lift=1.01})
                group:place("friseur_werkzeug",{x=side*6.61,z=z,yaw=yaw,lift=0.932})
                group:place("friseur_pflege",{x=side*6.68,z=z+0.52,yaw=yaw,lift=0.932})
                group:place("friseur_foehn",{x=side*6.62,z=z-0.54,yaw=yaw,lift=0.932})
            end
        end
        group:place("friseur_rollwagen",{x=3.14*side,z=-5.7,yaw=yaw})
        group:place("friseur_farbschale",{x=3.14*side,z=-5.7,lift=0.868})
        group:place("friseur_waschplatz",{x=side*1.14,z=-10.44})
    end
    group:place("friseur_wandbild",{z=-11.99,lift=1.22,scale=0.91})
end

local function artist(group,s)
    local style = s.id=="threadline" and "mohn" or "stich"
    for side=-1,1,2 do
        local compact = s.floor==1 and side<0
        local x = side*(compact and 2.45 or 3.24)
        local z = compact and -2.35 or -5.46
        local outward = compact and 1 or side
        group:place("tattoo_stuhl_"..style,{x=x,z=z,yaw=-side*13})
        group:place("tattoo_leuchte",{x=x+outward*1.08,z=z-0.19,yaw=-outward*90})
        group:place("tattoo_schrank",{x=x-outward*1.16,z=z-0.42})
        group:place("tattoo_farben",{x=x-outward*1.16,z=z-0.56,lift=0.902})
        group:place("tattoo_stift",{x=x-outward*1.16,z=z-0.35,lift=0.902})
        group:place("krankenhaus_hocker",{x=x-outward*1.16,z=z+0.51})
    end
    group:place("tattoo_motive_"..style,{x=s.half-0.01,z=-5.42,yaw=-90,lift=0.93,scale=0.75})
    group:place("krankenhaus_waschplatz",{z=-11.66})
    group:place("krankenhaus_spender",{x=0.77,z=-11.99,lift=1.35})
    group:place("friseur_wandbord",{z=-11.99,lift=1.61})
    group:place("friseur_tuecher",{z=-11.81,lift=1.859})
end

local function gallery(group)
    for i,id in ipairs({"stich","mohn"}) do
        group:place("tattoo_motive_"..id,{x=i*4.4-5.8,z=-11.98,lift=1.09})
    end
    group:place("friseur_wartebank",{x=6.36,z=-6.8,yaw=-90})
    group:place("friseur_couchtisch",{x=4.68,z=-6.8})
    group:place("krankenhaus_zeitschrift",{x=4.72,z=-6.83,lift=0.484})
    group:place("krankenhaus_gruenpflanze",{x=-5.76,z=-10.66})
end

local function group(layer,site,offset,y)
    local level = setmetatable({height=function() return y end},{__index=layer})
    return level:group({x=site.origin.x,z=site.origin.z-offset})
end

return function(objects,s)
    local street = group(objects,s,0,C.top)
    welcome(street)
    local work = street
    if s.floor>0 then
        gallery(street)
        work = group(objects.polizeiFloors[s.floor],s,s.offset,C.base)
    elseif s.number then
        lounge(street)
        street:place("tattoo_motive_stich",{x=-6.99,z=-2.09,lift=1.13,yaw=90,scale=0.74})
    end
    suite(work,s)
    if s.number then artist(work,s) else hair(work,s) end
end
