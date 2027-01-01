-- Two neighbours share one house over the network: a flat door, a storey and a lift ride reach both of them.
if not net then return end
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local server,join,listen = require("tests.loopback")()
local sim = server.sim
local clients = {join("Nora"),join("Tom")}

local function await(what,check)
    listen(function()
        for _,client in ipairs(clients) do
            if not client.players[client.id] or not check(client) then return false end
        end
        return true
    end,what,5)
end

local function floor(client,id)
    local p = client.players[id]
    return p and (p.state.floor or 0)
end

await("Nobody arrived",function() return true end)
Stock.all()
local unit = assert(Stock.units["ashbank-chain-36/3a"])
local b,n = unit.building,unit.level
local door
for _,d in ipairs(Storeys.get(sim.world.objects,b,n).doors) do
    if d.unit==unit and d.style=="flat" then door = d end
end
local side = door.swing>0 and -1 or 1
for i,client in ipairs(clients) do
    local p,far = sim.players[client.id],0.3+0.8*i
    p.x,p.z,p.state.floor = door.x+side*far*door.sin,door.z+side*far*door.cos,n
end
await("The storey is missing",function(client)
    return floor(client,clients[1].id)==n and floor(client,clients[2].id)==n and sim.tick>=(sim.players[client.id].nextAction or 0)
end)
clients[1]:action("use")
await("The open door is missing",function(client) return client.open[door.id] end)

local x,z = b:point(b.plans[n].lift.x,b.plans[n].lift.z)
for i,client in ipairs(clients) do
    local p = sim.players[client.id]
    p.x,p.z = x+0.4*(2*i-3),z
end
await("Nobody may ride",function(client) return sim.tick>=(sim.players[client.id].nextAction or 0)+2 end)
clients[1]:action("lift:"..n+2)
await("The ride is missing",function(client)
    return floor(client,clients[1].id)==n+2 and floor(client,clients[2].id)==n
end)
for _,client in ipairs(clients) do client:close("Done") end
