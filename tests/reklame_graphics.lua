local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Stations = require("games.linden.island.stations")
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build/reklame"
assert(os.ensureDirectory(output))
window.open(1280, 800, "Lindenholm · Ladenschilder", true)
window.limit(0)
assert(not window.visible())
local fonts = require("engine.client.fonts").new()
local scene = Scene.new(world, Style, fonts)
local player, count = Game.spawn(1,"Gast"), 0

-- Stand on the public pavement and look at the actual shop in its street.
local function capture(name, x, z, tx, tz, height, fov, hour)
    if arg[4] and arg[4] ~= name then return end
    local eye = {x=x, y=world:height(x,z)+1.62, z=z}
    local target = {x=tx, y=world:height(tx,tz)+height, z=tz}
    local camera = {eye=eye, target=target, yaw=math.atan2(tx-x,z-tz)}
    player.x, player.z = x, z
    Style.fov = fov
    world.environment = Game.environment.preview(hour or 14.5)
    scene:update(player, {}, 2, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    scene:render(player, {}, camera, 2)
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
    count = count+1
end

capture("buchladen", 3189.7,-2096.6, 3195,-2100.2, 2.44, 49)
capture("fleetleder", 89.2,-115.8, 82.4,-120.2, 2.58, 46)
capture("tiedje", -35.6,-115.5, -25.5,-120.3, 2.67, 43)
capture("marktreihe", -36,-114.6, -16,-119.3, 3.26, 56, 17)
capture("kaimetrik", 491.7,3476.8, 497.1,3481.9, 2.32, 54)
capture("velten", -50.2,-76.3, -56,-83.3, 2.28, 51)
capture("eis", 3188.4,-2095.9, 3182.2,-2100.4, 2.28, 48)
capture("kiosk", 441.8,3572.5, 442.36,3567.14, 1.82, 43)
capture("werfttor", 407.6,3549.97, 401.4,3548.81, 1.5, 37)
capture("kai", 451.16,3577.24, 446.71,3579.2, 1.6, 37)

for i, s in ipairs({-1,1,1,-1,1,-1,1}) do
    local site = Stations.list[i]
    local x, z = Stations.point(site, 17.4+s*1.23,s*11.74)
    local tx, tz = Stations.point(site, 17.4,s*6.2)
    capture(site.id, x,z, tx,tz, 2.13, 44)
end
assert(count > 0 and fonts.sheets.emblems and fonts.sheets.posters or count == 1)
print("PASS reklame | " .. count .. " local shop and print views")
