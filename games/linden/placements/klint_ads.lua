local Routes = require("games.linden.klint.transit.routes")
local faces = {"signal","morrow","langford","vega"}

return function(objects)
    local function mount(model,x,y,z,yaw)
        objects:place("klint_ad_"..model,{x=x,z=z,lift=y,yaw=yaw})
    end
    for _,p in ipairs(require("games.linden.klint.transit.boards")) do
        mount(p.model,p.x,p.y,p.z,p.angle)
    end
    for i,x in ipairs({248,264,280}) do mount(faces[i],x,0.56,12032.14,0) end
    for i,p in ipairs(Routes.points) do
        if not p.kind then
            local c,s = math.cos(p.yaw),math.sin(p.yaw)
            mount(faces[i%4+1],p.x+1.996*c-0.765*s,0.59,p.z-1.996*s-0.765*c,p.degrees)
        end
    end
    objects:place("klint_column_city",{x=88.65,z=13094.2,yaw=-90})
    objects:place("klint_column_travel",{x=89.48,z=13087.25,yaw=-62})
end
