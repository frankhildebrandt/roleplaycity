local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Fleet = require("games.linden.vehicles")
local world = require("engine.world").new(Game.layout)
world.vehicles = Fleet.new(world)
local path = arg[3] or "build/inselspuren"
assert(os.ensureDirectory(path))
window.open(1280, 800, "Lindenholm · Inselspuren", true)
window.limit(0)
assert(not window.visible())

local scene = Scene.new(world, Style, require("engine.client.fonts").new())
local player = Game.spawn(1, "Gast")
local count = 0

-- Thin patches and posters must stay on the same side of their support as the camera moves.
local function flicker(name, camera)
    local width, height = window.renderSize()
    local changes = require("tests.surface_changes").new(width, height)
    local file = path .. "/probe-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    for i = 1, 8 do
        camera.eye.x, camera.target.x = camera.eye.x+0.00005, camera.target.x+0.00005
        camera.eye.z, camera.target.z = camera.eye.z+0.00004, camera.target.z+0.00004
        scene:render(player, {}, camera, 2)
        assert(window.screenshot(file))
        window.finish()
        local f = assert(io.open(file, "rb"))
        local pixels = f:read("*a")
        f:close()
        assert(os.remove(file))
        changes:sample(pixels)
    end
    local unstable = changes:count()
    print(("Flicker %s: %d / %d pixels"):format(name, unstable, width*height))
    assert(changes.peak > 0 and unstable < width*height/10000, "Unstable or empty image: " .. name)
end

-- Real cells and parked cars, with no server session, profiles or player input.
local function capture(name, x,z,h, tx,tz,th, fov,hour)
    if arg[4] and arg[4] ~= name then return end
    local eye = {x=x, y=world:height(x,z)+h, z=z}
    local aim = {x=tx, y=world:height(tx,tz)+th, z=tz}
    local camera = {eye=eye, target=aim, yaw=math.atan2(tx-x,z-tz)}
    player.x, player.z = x, z
    Style.fov = fov
    world.environment = Game.environment.preview(hour or 14)
    scene:update(player, {}, 2, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    scene:render(player, {}, camera, 2)
    assert(window.screenshot(path .. "/" .. name .. ".png"))
    window.finish()
    flicker(name, camera)
    print("PASS " .. name)
    count = count+1
end

capture("buchladen", 9.16,4.22,1.58, 8.59,2.69,0.89, 39)
capture("durchgang", 21.76,-1.07,1.62, 19.2,-3.65,1.18, 46,10)
capture("beetrand", -10.73,4.37,1.6, -8.67,6.11,0.2, 45,15.3)
capture("markt", -14.26,-53.55,1.67, -16.12,-56.18,0.34, 49)
capture("uhrturm", -12.98,-86.23,1.65, -14.89,-89.83,1.03, 43)
capture("brunnen", 42.64,-2.61,1.55, 44.68,-3.74,0.18, 47)
capture("umzug", -78.312,-99.269,1.63, -76.082,-95.851,0.86, 47)
capture("altglas", 69.285,53.739,1.61, 67.252,50.793,0.627, 42)
capture("schach", -13.141,89.558,1.67, -11.114,86.978,0.562, 40)
capture("balkon", 65.676,32.029,6.886, 63.526,35.147,4.837, 33,14.1)
capture("rosen", -3557.943,-723.885,1.61, -3559.862,-727.141,0.741, 39)
capture("westhafen", -3537.209,-723.101,1.63, -3533.446,-727.162,0.541, 36)
capture("beet", 754.924,-1569.355,1.56, 753.775,-1572.147,0.346, 42)
capture("holz", -893.757,-4044.614,1.66, -891.212,-4047.142,0.554, 40)
capture("anstrich", 386.096,3425.754,1.52, 384.975,3423.539,0.607, 45)
capture("oel", 456.652,3525.889,1.61, 458.168,3522.944,0.445, 44)
capture("reifen", 459.797,3502.675,1.58, 462.125,3505.288,0.469, 39)
capture("saege", 331.819,3403.292,1.61, 330.174,3406.299,0.481, 47)
capture("ladung", 542.334,3526.374,1.65, 539.673,3522.822,0.637, 44)
capture("netz", 389.319,3543.441,1.622, 391.247,3541.716,0.342, 43)
capture("werft", 389.295,3525.738,1.64, 387.089,3522.571,0.883, 43)
capture("tagesfang", -3470.116,-745.738,1.67, -3467.494,-742.706,0.651, 39)
capture("strandkorb", 3277.648,-2089.487,1.52, 3276.347,-2091.795,0.611, 47)
capture("strandburg", 3277.648,-2089.487,1.52, 3276.347,-2091.795,0.242, 34)
capture("badetuch", 3286.177,-2105.838,1.64, 3284.548,-2107.028,0.471, 48)
capture("drache", 3284.348,-2087.611,1.61, 3282.244,-2086.339,0.216, 43)
capture("pause", 3279.802,-2066.366,1.51, 3278.511,-2066.907,0.672, 44)
capture("auftritt", -3515.161,-671.926,1.63, -3513.524,-668.944,0.939, 47)
capture("kuttermond", -3554.863,-707.769,1.534, -3555.967,-709.724,0.206, 39)
capture("wuerfel", 176.797,-163.758,1.624, 178.089,-160.999,1.087, 48, 17)
capture("herz", 172.142,-23.729,1.665, 170.924,-20.465,1.097, 46)
capture("kette", 327.341,3503.182,1.474, 326.193,3505.508,0.886, 47)
capture("stadtring", -114.631,-157.121,1.638, -112.764,-158.433,0.07, 50)
capture("marktgasse", -26.951,-47.843,1.51, -28.121,-46.177,0.165, 49)
capture("platten", -9.865,-63.422,1.61, -8.43,-65.339,0.071, 49)
capture("druckerei", -69.411,-1.829,1.63, -67.187,-3.228,1.085, 45)
capture("hof", 67,25.9,1.67, 67,35.266,4.647, 48, 16)
capture("fass", -3521.826,-724.378,1.625, -3520.046,-727.016,0.362, 42,11)
capture("regatta", 388.781,3526.331,1.67, 387.883,3522.642,0.718, 43)
capture("treff", 179.352,-164.725,1.625, 178.189,-160.976,1.068, 42,18.3)
assert(count > 0, "Unknown trace view")
