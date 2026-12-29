local Game = require("games.linden")
local Routes = require("games.linden.klint.transit.routes")
local Menu = require("games.linden.klint.transit.menu")
local world = require("engine.world").new(Game.layout)
local rider = Game.spawn(1,"Robin")
local party = {rider}
local count = 0

for _,p in ipairs(Routes.points) do
    local x,z = p.x,p.z
    if not p.kind then x,z = x+math.sin(p.yaw)*0.72,z+math.cos(p.yaw)*0.72 end
    assert(not world:blocked(x,z,Game.radius),"Boarding point blocked at "..p.id)
    rider.x,rider.z = x,z
    assert(Routes.near(rider)==p)
    local menu = Menu.open({dismiss=function() end,dispatch=function(action)
        assert(Game.action(world,rider,party,action),action)
    end},p)
    for index,n in ipairs(p.lines) do
        menu:select(index)
        assert(menu.n == n)
        for i,id in ipairs(menu.options) do
            rider.x,rider.z = x,z
            if id ~= p.id then
                menu.row = i
                menu:ride()
                local dest = Routes.near(rider)
                assert(dest and dest==Routes.lines[n].stops[id],p.id.." -> "..id)
                assert(not world:blocked(rider.x,rider.z,Game.radius))
                count = count+1
            else
                assert(not Game.action(world,rider,party,"bus:"..n..":"..id))
            end
        end
    end
end

rider.x,rider.z = 94,13047.7
for _,action in ipairs({"bus:1:central","bus:3:ash","bus:3:klint","bus:3:field","bus:3:central:1"}) do
    assert(not Game.action(world,rider,party,action))
end
for _,key in ipairs({"car","floor","lift","bed","depth","climb","sitting","carry","ragdoll"}) do
    local old = rider.state[key]
    rider.state[key] = 1
    assert(not Game.action(world,rider,party,"bus:3:central"))
    rider.state[key] = old
end
rider.x,rider.z = 84,13059
assert(not Game.action(world,rider,party,"bus:3:central"))
print(("Klint Transit · %d directed trips"):format(count))
