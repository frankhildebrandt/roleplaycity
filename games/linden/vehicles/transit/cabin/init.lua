local Body = require("games.linden.vehicles.coachwork.body")
local Roof = require("games.linden.vehicles.transit.roof")
local Side = require("games.linden.vehicles.transit.cabin.side")
local house = require("games.linden.vehicles.transit.cabin.house")
local inside = require("games.linden.vehicles.transit.cabin.inside")
local mirrors = require("games.linden.vehicles.transit.cabin.mirrors")
local Nose = require("games.linden.vehicles.transit.cabin.nose")

-- The cab of a transporter. The driver sits above the front axle, so the doors end above the wheels.
return function(g, spec, level, paint, accent)
    local body = Body.new(g, spec, level, paint, accent)
    Nose.build(body)
    Side.build(body)
    house(body)
    Roof.build(body, spec.coach.roof.accent and accent)
    Roof.lining(body, 0x70706a)
    inside(body)
    mirrors(body)
    return body
end
