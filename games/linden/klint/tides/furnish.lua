local Site = require("games.linden.klint.tides.site")
local Plan = require("games.linden.klint.tides.plan")
local Seats = require("games.linden.klint.tides.seats")

local function ceremony(place)
    local stage = Site.stage
    place("gezeiten_bogen",0,stage.v+1.35,180)
    place("gezeiten_pult",-2.05,stage.v-0.75,160)
    for side=-1,1,2 do
        place("gezeiten_gesteck",side*3.55,stage.v-0.5,side*50)
        place("gezeiten_gesteck",side*2.15,-7.1,side*20)
    end
    for _,s in ipairs(Seats.rows) do place(s[4] and "gezeiten_stuhl_strauss" or "gezeiten_stuhl",s[1],s[2],s[3]) end
    for _,v in ipairs({-5.6,-4.2,-2.8,-1.4,0}) do
        for side=-1,1,2 do place("gezeiten_windlicht",side*0.98,v) end
    end
end

local function feast(place)
    local v = Site.feast.v
    place("gezeiten_tafel",0,v,0)
    place("gezeiten_bar",0,v,0)
    place("gezeiten_torte",4.5,v-5.3,-140)
    for _,s in ipairs(Seats.table) do place("gezeiten_stuhl",s[1],s[2],s[3]) end
    place("klint_wohn_beistelltisch",4.7,v+5.5)
    place("eigenheim_terrassensessel",3.75,v+5.9,80)
    place("eigenheim_terrassensessel",5.6,v+4.85,-80)
end

-- Two bowls mark the way in from the street. Low lamps follow the boards on alternating sides.
local function approach(objects)
    for side=-1,1,2 do objects:place("gezeiten_gesteck",{x=693+side*1.85,z=12846.4,yaw=side*30}) end
    local next,side,along = 9,1,0
    for i=2,#Plan.walk do
        local a,b = Plan.walk[i-1],Plan.walk[i]
        local dx,dz = b.x-a.x,b.z-a.z
        local size = math.sqrt(dx*dx+dz*dz)
        along = along+size
        if along>=next then
            objects:place("eigenheim_wegleuchte",{x=b.x-side*1.5*dz/size,z=b.z+side*1.5*dx/size})
            next,side = along+9.5,-side
        end
    end
    for _,p in ipairs({{12.6,-35.5,20,1},{14.4,-31,110,0.85},{-12.8,-36.5,250,1.05}}) do
        local x,z = Site.point(p[1],p[2])
        objects:place("eigenheim_strandkiefer",{x=x,z=z,yaw=p[3],scale=p[4]})
    end
end

-- Regular objects, so guests can take every chair.
return function(objects)
    for _,id in ipairs({"gezeiten_stuhl","gezeiten_stuhl_strauss"}) do
        local shape = objects.library[id] or objects:define(id,{})
        shape.seats = shape.seats or {{z=0.04}}
    end
    local group = objects:group({x=Site.origin.x,z=Site.origin.z,yaw=math.deg(Site.turn)})
    local function place(id,u,v,yaw) group:place(id,{x=u,z=v,yaw=yaw or 0}) end
    ceremony(place)
    feast(place)
    approach(objects)
end
