-- render.py stages the client next to the game assets, three folders below the root.
package.path = "../../../?.lua;../../../?/init.lua"
local Game = require("games.linden")
local Bench = require("tests.bench_objects")
local sites = require("games.linden.places.stories.sites")
local world = require("engine.world").new(Game.layout)
local style = setmetatable({}, {__index = require("games.linden.client")})
local selected = {}
for i = 2, #arg do selected[arg[i]] = true end

window.open(1440, 900, "Lindenholm", true)
window.limit(0)
local scene = require("engine.client.scene").new(world, style, require("engine.client.fonts").new())

local function photo(id, name, eye, aim, fov, hour)
    if next(selected) and not selected[id] then return end
    local site = sites[id]
    local y = world:height(site.x, site.z)
    local function point(p) return {x = site.x+p[1], y = y+p[2], z = site.z+p[3]} end
    local camera = {
        eye = point(eye), target = point(aim), floor = y,
        yaw = math.atan2(aim[1]-eye[1], eye[3]-aim[3]),
    }
    style.preview, style.fov = Game.environment.preview(hour or 15), fov or 60
    local focus = {id = 0, x = camera.eye.x, z = camera.eye.z}
    scene:update(focus, {}, 5, true)
    local measure = Bench.measure(scene)
    scene:render(focus, {}, camera, 5)
    local stats = measure()
    local key = id .. "-" .. name
    assert(window.screenshot(arg[1] .. "/" .. key .. ".png"))
    window.finish()
    print(("%s  %d instances, %d batches, %d triangles (LOD %d/%d/%d)"):format(
        key, stats.instances, stats.batches, stats.triangles, unpack(stats.lod)))
end

photo("bogen", "lage", {95, 44, -92}, {0, 3.8, 3.6}, 22)
photo("bogen", "steg", {15, 11.6, -13}, {0, 4.2, 3.4}, 52, 16.3)
photo("bogen", "treppe", {-.67, 1.68, -14.65}, {.33, 4.15, 1.5}, 69)
photo("bogen", "gipfel", {-2.6, 5.52, 1.13}, {.86, 4.53, 8.23}, 70, 17)
photo("bogen", "ferne", {2.8, 5.53, 8.55}, {1.8, 4.91, 13}, 61, 14)
photo("bogen", "buch", {-4.41, 5.49, 5.31}, {-5.492, 5.03, 5.036}, 61)
photo("bogen", "pfad", {339.81, -314.72, 1731.75}, {338.26, -314.96, 1728.61}, 61)

photo("glutbucht", "lage", {69, 21, -24}, {0, 1, 1}, 36, 16.7)
photo("glutbucht", "camp", {-13.5, 14.7, -16.8}, {.7, .82, 1.71}, 60, 16.7)
photo("glutbucht", "abend", {-1.43, 1.57, -3.16}, {1.19, 1.08, 2.4}, 68, 18.6)
photo("glutbucht", "feuer", {-1.59, 1.57, -3.25}, {1.26, 1.04, 2.4}, 68, 15.4)
photo("glutbucht", "waschhaus", {-6.41, 1.64, 5.13}, {-12.5, 1.42, 8.73}, 51)
photo("glutbucht", "ufer", {9.7, 1.59, 3.58}, {15.8, 1.17, .07}, 64)
photo("glutbucht", "zelt", {-5.03, 1.53, -2.47}, {-9.8, .97, -5.68}, 64, 17)

photo("wurzel", "lage", {64, 49, 12}, {-1, 2, -1}, 36)
photo("wurzel", "lichtung", {23.9, 17.38, -1.27}, {-.52, .81, -.04}, 62, 15.3)
photo("wurzel", "wagen", {2.01, 1.67, -3.17}, {-4.25, 1.51, -10.76}, 59)
photo("wurzel", "beete", {14.04, 1.68, -2.14}, {7.05, 1.19, -8.7}, 63)
photo("wurzel", "kompost", {4.77, 1.56, -11.92}, {3.23, .62, -12.88}, 66)
photo("wurzel", "runde", {2.65, 1.64, -1.92}, {-3.18, 1.04, .26}, 68, 17.4)
photo("wurzel", "musik", {-13.51, 1.63, -.32}, {-15.7, 1.22, -.23}, 76)

photo("faerberei", "lage", {83, 24, -29}, {-.6, 4.2, 0}, 33)
photo("faerberei", "werk", {23.86, 5.04, -9.82}, {2.1, 4.47, -.57}, 61, 11)
photo("faerberei", "tor", {18.54, 1.63, -.8}, {4.59, 2.77, -.2}, 66, 13)
photo("faerberei", "halle", {6.22, 1.64, 1.59}, {.51, 1.52, -.65}, 73, 15.26)
photo("faerberei", "gang", {-.75, 1.67, -8.84}, {-3.29, 1.38, -7.37}, 79, 16)
photo("faerberei", "nachtfalter", {-6.14, 1.61, -2.89}, {-10.24, 1.88, 3.7}, 76, 19.34)
photo("faerberei", "mond", {-8.91, 1.62, 1.52}, {-11.52, 1.88, 3.18}, 82, 16)
photo("faerberei", "koffer", {-5.98, 1.33, 2.15}, {-7.44, 1.32, 2.86}, 76, 20.45)

photo("schrott", "lage", {139, 61, 44}, {-3, 3, 0}, 37)
photo("schrott", "hof", {62.7, 46.31, 29.89}, {4.11, 1.94, 2.29}, 56, 14.58)
photo("schrott", "treff", {51.2, 4.5, 10.1}, {42, 2.45, .6}, 62, 15.1)
photo("schrott", "tor", {54.16, 1.72, -3.57}, {40.41, 3.23, -.41}, 66, 12.75)
photo("schrott", "waage", {33.15, 1.68, -.94}, {18.93, 1.27, -4.43}, 61, 14)
photo("schrott", "buero", {19.23, 1.71, -9.61}, {24.31, 1.41, -11.94}, 75)
photo("schrott", "annahme", {24.74, 1.63, -5.14}, {22.71, 1.54, -10.16}, 71)
photo("schrott", "mulden", {14.46, 1.68, 14.24}, {21.57, 2.32, 25.7}, 63)
photo("schrott", "lager", {12.31, 1.69, -25.49}, {17.03, 1.93, -33.78}, 62)
photo("schrott", "berg", {9.7, 1.68, 4.41}, {-15.7, 4.6, .87}, 74, 14)
photo("schrott", "kran", {9.28, 1.71, .47}, {-10.64, 7.01, -11.55}, 73, 16)
photo("schrott", "schicht", {20.11, 7.79, 18.24}, {8.63, 1.71, -1.11}, 73, 19.67)
