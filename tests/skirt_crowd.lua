local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local speeds = {1.55, 3.25, 5.8, 7.6}

-- Run the same 80 animated actors on both sides of a change, with no world or network.
local function actor(i, top, bottom)
    local look = Look.neutral()
    look.body, look.build = i % 40 < 20 and 1 or 2, i < 40 and 1 or 9
    look.outfit, look.top, look.trousers, look.skirt, look.skirtColor = 8, 30, 8, 2 + i % 20, 10
    look.stockings, look.stockingsColor = 22, 3
    if top then
        look.top, look.bottom, look.skirt, look.stockings = top, bottom, 1, 1
        look.shoes, look.socks = 4, 4
    end
    return {
        id = i + 1, x = (i % 10 - 4.5) * 1.1, z = (math.floor(i / 10) - 3.5) * 1.1,
        distance = 0, avatar = Avatar.new(), state = {walk = 1, wave = 0, look = Look.encode(look)},
    }
end

local function advance(players, frame)
    for i, p in ipairs(players) do
        local step = (frame + i) % 80
        p.speed = step < 62 and speeds[i % 4 + 1] or 0
        p.yaw = 0.9 * math.sin((frame + 11 * i) / 18)
        p.distance = p.distance + p.speed / 60
        p.avatar:animate(p, frame / 60)
    end
end

return function(renderer, top, bottom)
    local players, poses, cpu, total = {}, {}, {}, {}
    for i = 0, 79 do players[i + 1] = actor(i, top, bottom) end
    local w, h = window.size()
    assert(window.syncGPU(), "The skirt benchmark requires GPU synchronization")
    for frame = 1, 120 do
        local start = clock.now()
        advance(players, frame)
        local animated = clock.now()
        window.begin()
        overlay.clear(0x243b42)
        renderer:studio(23, 0.85, 26, w / 2, h / 2, false, -0.5)
        for _, p in ipairs(players) do p.avatar:draw(renderer, p, frame / 60, 15) end
        renderer:finish()
        window.finish()
        local submit = clock.now()
        window.syncGPU()
        if frame > 30 then
            poses[#poses + 1] = 1000 * (animated - start)
            cpu[#cpu + 1] = 1000 * (submit - start)
            total[#total + 1] = 1000 * (clock.now() - start)
        end
    end
    table.sort(poses)
    table.sort(cpu)
    table.sort(total)
    print(("%s actors=%d frames=%d pose_ms=%.3f cpu_ms=%.3f frame_ms=%.3f p95_ms=%.3f")
        :format(top and "cloth" or "skirts", #players, #total, poses[45], cpu[45], total[45], total[86]))
end
