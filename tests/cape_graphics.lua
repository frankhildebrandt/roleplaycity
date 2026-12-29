local Game = require("games.linden")
local Cape = require("games.linden.places.cape.world")
local Camera = require("engine.client.camera")
local Scene = require("engine.client.scene")
local Visit = require("tests.cape_visit")
local world = require("engine.world").new(Game.layout)
local style = setmetatable({}, {__index = require("games.linden.client")})
local output = arg[3] or "build/cape"
assert(os.ensureDirectory(output))
window.open(1280, 800, "Lindenholm · Nordhalbinsel", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local time = 0

local views = {
    stern = {
        day = {-12,6,19, 0,5.34,0, 44}, night = {8.5,2.2,20.8, 0,5.8,0, 47},
        inside = {2.89,1.7,2.6, -0.43,2.22,-1.63, 66},
        feature = {-2.91,2.12,-4.06, 0,3.83,-0.41, 88},
        group = {0.14,2.03,-4.74, 0,1.89,0.64, 74}, focus = {0,4.84,19},
    },
    seefunk = {
        day = {9,6.41,27.75, 0,9.84,0, 53}, night = {-3.51,1.68,21, 0,7.58,0, 69},
        inside = {1.08,1.63,2.57, 0,1.23,-1.46, 60},
        feature = {-4.637,1.63,-0.443, -2.34,1.71,-3.93, 62},
        group = {-3.89,1.84,1.985, 0.08,1.18,-0.98, 56}, focus = {0,10.43,28},
    },
    bergwacht = {
        day = {15,13,21, 5.83,1.56,0, 51}, night = {10.5,6.41,23.12, 6.24,2.13,0, 54},
        inside = {-0.46,1.71,4.36, -0.4,1.37,-1.343, 79},
        feature = {0.289,1.67,1.82, 4.31,1.399,-0.48, 62},
        group = {-1.1,1.83,1.934, -4.43,1.22,-0.69, 61}, focus = {5.72,2.47,25},
    },
    kapelle = {
        day = {12,6.98,21.8, 1.84,6.27,0.84, 48}, night = {-2.83,1.74,20, 0.67,5.72,0, 59},
        inside = {0,1.63,4.32, 0,1.987,-1.76, 74},
        feature = {7.6,1.84,6.53, 7.19,1.22,-1.22, 65},
        group = {1.79,1.84,-4.91, -0.38,1.19,0.28, 67}, focus = {2.18,6.42,23},
    },
    schiefer = {
        day = {13,8.34,25, 0,4.41,0, 49}, night = {1.31,1.63,17.1, -0.96,4.29,0, 62},
        inside = {8.54,1.72,6.64, 1.52,2.46,0.38, 72},
        feature = {3.27,1.58,4.8, 4.69,1.42,0.23, 60},
        group = {-4.41,1.81,10.38, -5.28,1.5,4.12, 74}, focus = {0,4.83,26},
    },
}

-- Check the actual travel camera, the lit room and all four streamed detail levels.
local function inspect(site)
    local id, s = site.target.id, site.facing
    local view = views[id]
    local function point(x,y,z)
        return {x = site.x+s*x, y = site.y+y, z = site.z+s*z}
    end
    local function capture(name, hour, coords, detail, party)
        local player, actors, camera = Game.spawn(1,"Mira"), {}, Camera.new()
        if coords then
            actors = party or actors
            local x, y, z, u, v, w, fov = unpack(coords)
            camera.eye, camera.target = point(x,y,z), point(u,v,w)
            camera.yaw = math.atan2(s*(u-x), s*(z-w))
            player.x, player.z, style.fov = camera.eye.x, camera.eye.z, fov
        else
            player = Visit.arrive(world,site,actors,1)
            style.fov = 58
            camera.lastX, camera.lastZ = 0, 0
        end
        time = time+1
        world.environment = Game.environment.preview(hour,time)
        scene:update(player,actors,time,true)
        assert(#scene.tiles.queue == 0 and not scene.horizon.required)
        local cell = world.grid:at(site.x, site.z)
        local tile = scene.tiles.loaded[cell.id]
        assert((tile and tile.detail or 3) == detail, id .. " " .. name)
        if not coords then
            camera:place(world,style.viewpoint(camera,player,scene.avatars[1]))
            assert(not camera.inside)
        end
        scene:render(player,actors,camera,time)
        local path = output .. "/" .. id .. "-" .. name .. ".png"
        assert(window.screenshot(path))
        window.finish()
        print("PASS " .. path)
    end
    local day = s == 1 and 15 or 10
    capture("tag",day,view.day,0)
    capture("nacht",22,view.night,0)
    capture("ankunft",17,nil,0)
    capture("innen",21,view.inside,0)
    capture("detail",17,view.feature,0)
    capture("gruppe",19,view.group,0,Visit.sit(world,site))
    local x, y, fov = unpack(view.focus)
    capture("mittel",day,{16,22,55, x,y,0, fov},1)
    capture("fern",day,{22,46,112, x,y,0, fov*0.52},2)
    capture("horizont",day,{35,87,212, x,y,0, fov*0.28},3)
end

for _, site in ipairs(Cape.sites) do
    if not arg[4] or arg[4] == site.target.id then inspect(site) end
end
assert(time > 0, "Unknown place")
