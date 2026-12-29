local Frame = require("games.linden.scenery.city.frame")
local Belt = require("games.linden.klint.expressway.belt")
local draw = require("games.linden.klint.expressway.beltmesh")
local Mesh = require("games.linden.klint.expressway.mesh")
local Links = require("games.linden.klint.expressway.links")
local Clover = require("games.linden.klint.expressway.clover")
local Feeds = require("games.linden.klint.expressway.feeds")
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
        if p.column then Mesh.pier(k,p.column) end
    end
end

function Expressway.lights(renderer,cell,power)
    if power<=0 then return end
    local spans = Belt.at(cell)
    if not spans then return end
    for _,p in ipairs(spans) do
        if p.lamp then renderer:light(p.x,16.1,p.z,14,0xffbd78,power*1.35,true) end
    end
end

return Expressway
