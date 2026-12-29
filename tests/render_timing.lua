local Scenes = require("tests.render_scenes")
local Options = require("games.linden.settings.options")
local film = require("tests.film")
local profile = require("jit.profile")
local warmup, frames, dt = 12, 90, 1 / 60
local sizes = {klein = {1280, 800}, gross = {2560, 1600}}
local picks = {
    "kai-mittag", "kai-regen", "stadt", "pass", "forst", "cafe", "strasse-nachtregen", "salon-nacht", "baudi-halle",
}

local function find(name)
    for _, scene in ipairs(Scenes.list) do
        if scene.name == name then return scene end
    end
    error("Unknown scene " .. name)
end

local function percentile(values, share)
    return values[math.max(1, math.ceil(#values * share))]
end

-- With RPC_PROFILE set, sample every millisecond of CPU time whether Lua runs or the native code it called.
-- The signal can hit LuaJIT while it switches its dispatch table, so such a run may hang or end early.
local samples = {native = 0, all = 0}
local function sample(_, count, state)
    samples.all = samples.all + count
    if state == "C" then samples.native = samples.native + count end
end

-- The first list ends at submission. The second includes completion on the GPU.
-- The clock runs at game speed, so cached shadows refresh as often as they do in play.
local function measure(client, game, scene, walk)
    Scenes.enter(client, game, scene)
    Scenes.settle(client)
    client:render(0, "build/zeit.png")
    local me, cpu, total = client.session.players[1], {}, {}
    window.syncGPU()
    for i = 1, warmup + frames do
        local now = i * dt
        client.world.environment = Scenes.climate(game, scene, scene.hour + now * 12 / 3600)
        if walk then
            me.x, me.z, me.speed = me.x + math.sin(scene.yaw) * 5.8 * dt, me.z - math.cos(scene.yaw) * 5.8 * dt, 5.8
        end
        client.actors:update(client.session.players, dt)
        if i == warmup + 1 then samples.native, samples.all = 0, 0 end
        local before = clock.now()
        client:render(now)
        local submitted = clock.now()
        window.syncGPU()
        if i > warmup then
            cpu[#cpu + 1], total[#total + 1] = (submitted - before) * 1000, (clock.now() - before) * 1000
        end
    end
    table.sort(cpu)
    table.sort(total)
    return cpu, total
end

-- check3d timing [klein|gross] [graphics level 1 to 4] [scene]
return function(client, game)
    local width, height = unpack(sizes[arg[3] or "klein"])
    local level = tonumber(arg[4] or 2)
    Scenes.resize(width, height)
    Scenes.start(client, game)
    local values = Options.read()
    if level == 4 then
        require("games.linden.settings.presets").apply(values, level)
    else
        values.range, values.detail, values.rays = level, level, level
    end
    client.scene:configure(film(values))
    assert(window.syncGPU(), "Timing requires GPU synchronization")
    if os.getenv("RPC_PROFILE") then profile.start("i1", sample) end
    local w, h = window.renderSize()
    local all = {}
    for _, name in ipairs(arg[5] and {arg[5]} or picks) do
        for _, walk in ipairs({false, true}) do
            local cpu, total = measure(client, game, find(name), walk)
            for _, ms in ipairs(total) do all[#all + 1] = ms end
            local lua = samples.all > 0 and (" lua_share=%.2f"):format(1 - samples.native / samples.all) or ""
            print(("timing scene=%s walk=%s width=%d height=%d level=%d cpu_p10=%.2f cpu_median=%.2f "
                   .. "frame_p10=%.2f frame_median=%.2f frame_p95=%.2f%s")
                  :format(name, tostring(walk), w, h, level, percentile(cpu, 0.1), percentile(cpu, 0.5),
                          percentile(total, 0.1), percentile(total, 0.5), percentile(total, 0.95), lua))
            io.flush()
        end
    end
    table.sort(all)
    local sum, slow, count = 0, 0, math.ceil(#all * 0.01)
    for i, ms in ipairs(all) do
        sum = sum + ms
        if i > #all - count then slow = slow + ms end
    end
    print(("timing frames=%d mean=%.3f p50=%.3f p95=%.3f p99=%.3f worst1=%.3f max=%.3f")
          :format(#all, sum/#all, percentile(all, 0.5), percentile(all, 0.95),
                  percentile(all, 0.99), slow/count, all[#all]))
    io.flush()
    os.exit(0)
end
