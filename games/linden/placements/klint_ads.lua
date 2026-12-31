local Routes = require("games.linden.klint.transit.routes")
local faces = {
    "signal","seradine","morrow","stoopline","langford","kilnhand","vega","pennyloom",
    "strobelle","plainfare","ironhook","offgrain",
}

-- A smaller print fits below the horizontal rail, between two uprights of the site fence.
local function hoarding(objects,model,x,z,side)
    objects:place("klint_ad_"..model,{
        x=x,z=z-side*0.0485,lift=0.24,scale=0.9,yaw=side==1 and 0 or 180,
    })
end

return function(objects)
    local function mount(model,x,y,z,yaw)
        objects:place("klint_ad_"..model,{x=x,z=z,lift=y,yaw=yaw})
    end
    for _,p in ipairs(require("games.linden.klint.transit.boards")) do
        mount(p.model,p.x,p.y,p.z,p.angle)
    end
    for i,x in ipairs({248,264,280}) do mount(faces[2*i-1],x,0.56,12032.14,0) end
    for i,p in ipairs(Routes.points) do
        if not p.kind then
            local c,s = math.cos(p.yaw),math.sin(p.yaw)
            mount(faces[i%#faces+1],p.x+1.996*c-0.765*s,0.59,p.z-1.996*s-0.765*c,p.degrees)
        end
    end
    hoarding(objects,"strobelle",-138.9,11773,1)
    hoarding(objects,"pennyloom",134.35,11891,-1)
    hoarding(objects,"seradine",347.6,12253,1)
    hoarding(objects,"morrow",349.5,12253,1)
    hoarding(objects,"morrow",523.1,12275,-1)
    hoarding(objects,"kilnhand",911.75,12061,1)
    hoarding(objects,"vega",947.4,11795,-1)
    hoarding(objects,"offgrain",956.9,11795,-1)

    -- Only the exposed ends of the workshops under the Crosscut have no shutters or utilities.
    for _,stall in ipairs(require("games.linden.klint.arcade")) do
        local model = stall.trade=="radio" and "signal" or stall.trade=="tires" and "vega"
        if model then
            local unit = stall.unit
            local side = unit.x>stall.x and 1 or -1
            mount(model,unit.x+side*(unit.w/2+0.016),0.66,unit.z,side*90)
        end
    end
    objects:place("klint_column_city",{x=88.65,z=13094.2,yaw=-90})
    objects:place("klint_column_travel",{x=89.48,z=13087.25,yaw=-62})
end
