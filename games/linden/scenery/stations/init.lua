local Stations = require("games.linden.island.stations")
local Parts = require("games.linden.island.station_parts")
local Frame = require("games.linden.scenery.city.frame")
local Mast = require("games.linden.scenery.stations.mast")
local Canopy = require("games.linden.scenery.stations.canopy")
local Dispensers = require("games.linden.scenery.stations.dispensers")
local Workshop = require("games.linden.scenery.stations.workshop")
local Paving = require("games.linden.scenery.stations.paving")
local Posters = require("games.linden.scenery.stations.posters")
local Stops = {}
local models = {
    roof = Canopy.roof, post = Canopy.post, mast = Mast.draw, island = Paving.island,
    fuel = Dispensers.fuel, electric = Dispensers.electric, service = Workshop.service,
    tyres = Workshop.tyres, workshop = Workshop.workshop,
}

function Stops.draw(g, cell, site, detail)
    local frame = Frame.new(g, cell, site, detail)
    Paving.draw(frame, site)
    if detail < 2 then Posters.draw(frame, site) end
    for _, p in ipairs(Parts) do
        if detail < 3 or p.kind == "mast" or p.kind == "roof" or p.kind == "workshop" or p.kind == "post" then
            models[p.kind](frame:at(p.x,p.y,p.z), p)
        end
    end
end

function Stops.label(fonts, site)
    local function sign(text, x, y, z, size, degrees, color)
        local u, v = Stations.point(site,x,z)
        fonts.bold:sign(text, u, site.y+y, v, size, site.yaw+math.rad(degrees), color, 0.034)
    end
    Mast.label(sign)
    Canopy.label(sign)
    Dispensers.label(sign)
    Workshop.label(sign)
    Posters.label(fonts, sign, site)
end

function Stops.lights(renderer, site, power)
    if power <= 0 then return end
    for s = -1, 1, 2 do
        local x, z = Stations.point(site, Parts.mast, s*1.65)
        renderer:light(x, site.y+1.79, z, 4.35, 0xffc478, 0.76*power)
    end
    for _, kind in ipairs(Stations.lanes) do
        local bay = site.bays[kind]
        local color = kind == "electric" and 0x98eee8 or 0xffdfa8
        for s = -1, 1, 2 do
            local x, z = Stations.point(site, bay.offset, s*2.04)
            renderer:light(x, site.y+4.25, z, 7.35, color, 1.33*power)
        end
    end
end

return Stops
