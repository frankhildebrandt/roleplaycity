-- Fixed views relative to the demo's threshold. The camera never alters the imported geometry.
local Game = require("games.linden")

-- Inspect the real model cache and the transform streams the renderer submits for each LOD.
local function checkDistance(scene, site, player)
    local objects = scene.objects
    for _, distance in ipairs({3, 25, 65, 240}) do
        local eye = {x = site.x, y = scene.world:height(site.x, site.z) + 2, z = site.z + distance}
        local camera = {eye = eye, target = {x = site.x, y = eye.y, z = site.z - 6}, yaw = 0}
        objects:update(eye)
        scene:render(player, {}, camera, 1)
        window.finish()
        local batches = {}
        objects:draw({objects = function(_, model, level, stream)
            batches[model] = batches[model] or {}
            assert(not batches[model][level], "Duplicate draw for one model and level")
            batches[model][level] = #stream / 5
        end}, camera, false)
        local function count(name, level)
            local shape = objects.placements.library["krankenhaus_" .. name]
            local asset = objects.cache[shape]
            local batch = asset and batches[asset.model]
            return batch and batch[level] or 0
        end
        if distance == 240 then
            for _, name in ipairs({"haus", "dach", "vorplatz", "vordach", "emblem", "schriftzug",
                                   "ostfluegel", "ostdach", "ostweg"}) do
                assert(count(name, 2) == 1, "Missing distant exterior: " .. name)
            end
            assert(count("wartestuhl", 2) == 0)
        else
            local level = distance == 3 and 0 or distance == 25 and 1 or 2
            assert(count("wartestuhl", level) == 12 and count("rollwagen", level) == 2)
        end
    end
end

return function(scene, site, player, directory, frame)
    local actors = {}
    local ground = scene.world:height(site.x, site.z)
    local function point(x, y, z)
        return {x = site.x + x, y = ground + y, z = site.z + z}
    end
    local function capture(name, eye, target)
        local camera = {eye = eye, target = target, yaw = math.atan2(target.x - eye.x, eye.z - target.z)}
        scene:update(player, actors, 1, true)
        scene:render(player, actors, camera, 1)
        assert(window.screenshot(directory .. "/" .. name .. ".png"))
        window.finish()
    end
    capture("eingang", point(-6.3, 3.3, 12.7), point(0, 2.67, -1.05))
    capture("ostseite", point(20.13, 6.35, 14.14), point(3.43, 2, -3.81))
    capture("empfang", point(.04, 1.55, .28), point(0, 1.51, -4.72))
    capture("anmeldung", point(1.14, 1.61, -2.04), point(1.21, 1.00, -3.147))
    capture("untersuchung", point(-4.22, 1.60, -6.32), point(-4.82, 1.12, -9.83))
    capture("liege", point(-1.25, 1.32, -7.09), point(-4.76, 1.00, -9.82))
    capture("zimmer", point(4.42, 1.61, -6.14), point(4.43, 1.14, -10.82))
    capture("bett", point(4.02, 1.55, -8.37), point(2.36, 1.06, -10.93))
    capture("waschplatz", point(-3.15, 1.61, -6.84), point(-.48, 1.12, -9.2))
    checkDistance(scene, site, player)
    player.x, player.z = site.x + 10.35, site.z - 3.12
    capture("ostflur", point(8.09, 1.57, -3.12), point(11.71, 1.91, -3.12))
    assert(Game.action(scene.world, player, {player}, "use"))
    capture("buero", point(9.51, 1.62, -4.81), point(12.49, 1.19, -6.03))
    player.x, player.z = site.x + 13.11, site.z - 5.06
    player.state.look = require("games.linden.editor.templates").codes[2]
    actors[1] = player
    assert(Game.action(scene.world, player, actors, "use") and player.state.sitting)
    capture("arbeitsplatz", point(13.71, 1.58, -4.75), point(11.67, 1.13, -6.02))
    assert(Game.action(scene.world, player, actors, "use") and not player.state.sitting)
    player.x, player.z = site.x + 10.35, site.z - 3.12
    actors[1] = nil
    assert(Game.action(scene.world, player, {player}, "use"))
    player.x = site.x + 12.31
    assert(Game.action(scene.world, player, {player}, "use"))
    capture("toilette", point(10.28, 1.59, -1.75), point(11.48, 1.055, .38))
    capture("waschtisch", point(13.48, 1.57, -1.50), point(10.75, 1.19, .36))
    assert(Game.action(scene.world, player, {player}, "use"))
    player.x, player.z = site.x - 6.797, site.z - 2.28
    actors[1] = player
    assert(Game.action(scene.world, player, actors, "use") and player.state.sitting)
    capture("warten", point(-3.1, 1.50, -1.54), point(-6.9, 1.26, -3.1))
    capture("sitzprobe", point(-6.15, 1.11, -.69), point(-7.53, .78, -2.28))
    assert(Game.action(scene.world, player, actors, "use") and not player.state.sitting)

    -- Exercise the same controls and collision overlay as the local interactive session.
    local keypress, held
    window.focused = function() return true end
    input.pressed = function(code) return code == keypress end
    input.down = function(code) return code == held end
    keypress = key.f3
    frame(1 / 60)
    keypress = string.byte("E")
    frame(1 / 60)
    assert(player.state.sitting)
    keypress = string.byte("C")
    frame(1 / 60)
    keypress = string.byte("E")
    frame(1 / 60)
    assert(not player.state.sitting)
    keypress = key.f3
    frame(1 / 60)
    keypress, held = nil, string.byte("W")
    frame(1 / 60)
    assert(player.speed > 0)
    print("PASS clinic graphics, LODs, instancing, doors, seating, camera, collision overlay and movement")
end
