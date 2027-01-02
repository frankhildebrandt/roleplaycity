-- The Old Town Hall for the support and the project leads. Its floors join the civic buildings of Klint.
local Site = require("games.linden.klint.townhall.site")
local Facade = require("games.linden.klint.townhall.facade")
local Portal = require("games.linden.klint.townhall.portal")
local Garden = require("games.linden.klint.townhall.garden")
local Tower = require("games.linden.klint.townhall.tower")
local Lift = require("games.linden.klint.townhall.lift")
local roof = require("games.linden.klint.townhall.roof")
local finish = require("games.linden.klint.townhall.finish")
local core = require("games.linden.klint.townhall.core")
local floors = {[0]=require("games.linden.klint.townhall.public"),require("games.linden.klint.townhall.team")}
local Townhall = {ground=Site.ground}

function Townhall.build(b)
    Facade.build(b)
    if b.floor==0 then
        Portal.build(b)
        Garden.build(b)
    end
    finish(b)
    core(b)
    Lift.build(b)
    floors[b.floor](b)
end

function Townhall.draw(k,s)
    Facade.draw(k,s)
    Portal.draw(k,s)
    roof(k,s)
    Tower.draw(k,s)
    Garden.draw(k)
end

function Townhall.glass()
    return {x=Site.x,z=Site.z,runs=Facade.glass()}
end

return Townhall
