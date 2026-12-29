local Dives = require("games.linden.scenery.dives")
local sites = require("games.linden.places.dives")

local function measure(count, work)
    local times = {}
    for i=1,count do
        local start = clock.now()
        work(i)
        times[i] = 1000*(clock.now()-start)
    end
    table.sort(times)
    return times[math.ceil(count/2)],times[math.ceil(count*0.95)]
end

-- Keep the five positions, weather, camera and number of frames identical for direct comparisons.
return function(client, view, time)
    local p = sites[view.site].dive
    local cell = client.world.grid:at(p.x,p.z)
    local triangles
    local function build()
        local g = Geometry.new()
        Dives.draw(g,cell,0)
        triangles = g:vertexCount()/3
        g:release()
    end
    for _=1,5 do build() end
    local mesh = measure(30,build)
    local function frame(i)
        client.world.environment.seconds = 12+i/60
        client:render(time+i/60)
        window.syncGPU()
    end
    for i=1,12 do frame(i) end
    local median,high = measure(90,function(i) frame(i+12) end)
    print(("%s triangles=%d mesh_ms=%.2f frame_median_ms=%.2f frame_p95_ms=%.2f"):format(
        view.name,triangles,mesh,median,high))
end
