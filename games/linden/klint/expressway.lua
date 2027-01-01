local Frame = require("games.linden.scenery.city.frame")
local Belt = require("games.linden.klint.expressway.belt")
local draw = require("games.linden.klint.expressway.beltmesh")
local Mesh = require("games.linden.klint.expressway.mesh")
local Links = require("games.linden.klint.expressway.links")
local Clover = require("games.linden.klint.expressway.clover")
local Feeds = require("games.linden.klint.expressway.feeds")
local Soffit = require("games.linden.klint.expressway.soffit")
local Expressway = {populate=require("games.linden.klint.expressway.barriers")}
local horizon = {x=0,z=0}

function Expressway.draw(g,cell,detail)
    Links.draw(g,cell,detail)
    Clover.draw(g,cell,detail)
    Feeds.draw(g,cell,detail)
    local origin = detail==3 and horizon or cell
    local list = Belt.at(cell)
    if not list then return end
    for _,p in ipairs(list) do
        local k = Frame.new(g,origin,p,detail)
        draw(k,p)
        if p.column then Mesh.pier(k,p) end
        if Soffit.lit(p) then Soffit.draw(k) end
    end
end

-- One lamp below each head, so that the arms cast no shadow on the road.
function Expressway.lights(renderer,cell,power)
    if power<=0 then return end
    local function lamps(x,deck,z,yaw)
        local dx,dz = 3.2*math.sin(yaw),3.2*math.cos(yaw)
        for s=-1,1,2 do renderer:light(x+s*dx,deck+6.96,z+s*dz,12,0xffbd78,power,true) end
    end
    Links.lights(cell,lamps)
    for _,p in ipairs(Belt.at(cell) or {}) do
        if p.lamp then lamps(p.x,9,p.z,p.yaw) end
        if Soffit.lit(p) then renderer:light(p.x,7.1,p.z,12,0xffc07e,power*2.6,true) end
    end
end

return Expressway
