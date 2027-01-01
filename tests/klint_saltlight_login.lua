-- Log in again all over Saltlight. Three villas with upper storeys stood here before. Whoever left the game in one of
-- them stands on reachable ground afterwards and not in a pool.
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local place = require("games.linden.character.position")
local Pools = require("games.linden.klint.saltlight.pools")
local Site = require("games.linden.klint.saltlight.site")
local Walk = require("tests.usable.walk")
local world = require("engine.world").new(Game.layout)
local area = require("tests.klint_saltlight_area")
local Terrain = require("games.linden.island.terrain")
local walk = Walk.new(world,area):from(area.start.x,area.start.z)
local failures,logins = {},0

local function wake(x,z,storey)
    local p = Game.spawn(1,"Nora")
    local placed = place(world,p,{p},storey,{x=x,z=z,yaw=0},nil,Game.radius)
    Levels.advance(world,p)
    logins = logins+1
    if placed and Pools.ashore(p.x,p.z)==p.x and walk:spots(p.state.floor or 0,p.x,p.z,0.3)[1] then return end
    local u,v = Site.locate(x,z)
    local a,b = Site.locate(p.x,p.z)
    failures[#failures+1] = ("%.1f / %.1f on storey %d leads to %.1f / %.1f"):format(u,v,storey,a,b)
end

for x=area.x1+2,area.x2-4,1.5 do
    for z=area.z1+4,area.z2-4,1.5 do
        for storey=0,Terrain.blocked(x,z) and -1 or 2 do wake(x,z,storey) end
    end
end
assert(#failures==0,table.concat(failures,"\n"))
print(("Saltlight · %d logins"):format(logins))
