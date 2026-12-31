local Cab = require("games.linden.klint.airport.airfield.fleet.cab")
local Chassis = require("games.linden.klint.airport.airfield.fleet.chassis")
local freight = require("games.linden.klint.airport.airfield.fleet.freight")
local bodies = {
    fire = require("games.linden.klint.airport.airfield.fleet.tender"),
    fuel = require("games.linden.klint.airport.airfield.fleet.tanker"),
    cold = freight(true),
    cargo = freight(false),
}

-- One cab and three axles for the whole family. The body decides about paint, trim and equipment.
local function truck(k,kind)
    if k.detail==3 then return end
    local body = bodies[kind]
    Chassis.wheels(k)
    if k.detail>1 then
        Cab.distant(k,body.paint,body.trim)
        return body.distant(k)
    end
    Cab.draw(k,body.paint,body.trim)
    body.draw(k)
end

return function(site,x,z,angle,kind)
    site.part(truck,x,z,angle,kind)
    site.solid(x,z,2.64,8.63,kind=="fire" and 3.17 or 3.66,0,angle)
end
