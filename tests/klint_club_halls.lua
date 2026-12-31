if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Sites = require("games.linden.klint.clubs.sites")
local Shell = require("games.linden.klint.clubs.shell")

-- The shader dims these boxes at noon. They must match the clubs and stay inside their own buildings.
local function check(world)
    local file = assert(io.open("shaders/halls.glsl"))
    local source = file:read("*a")
    file:close()
    local half = assert(tonumber(source:match("halls%[i%]%.x%) < ([%d.]+)")))
    local count = 0
    for x,z,depth in source:gmatch("vec4%((%-?[%d.]+), ([%d.]+), ([%d.]+), [%d.]+%)") do
        x,z,depth = tonumber(x),tonumber(z),tonumber(depth)
        count = count+1
        local site = assert(Sites[count])
        assert(site.origin.x==x and site.origin.z==z,site.name.." has moved")
        assert(math.abs(Shell.back(site)-depth)<0.001,site.name.." has another depth")
        local b = world.grid:at(x,z-1).clubHouse
        assert(b.club==site and math.abs(b.x-x)+half<b.w/2 and depth<b.d,site.name.." dims a neighbour")
    end
    assert(count==#Sites,"A club stays bright at noon")
    print("Klint · 3 club halls keep the sky out at noon")
end

if ... then return check end
check(require("engine.world").new(require("games.linden").layout))
