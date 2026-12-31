-- Rotate all six draw orders per distance, reusing each pose for all three variants.
local orders = {{1,2,3}, {3,2,1}, {2,3,1}, {1,3,2}, {3,1,2}, {2,1,3}}
local function report(distance, samples, fast, single)
    local function stats(values)
        table.sort(values)
        local middle = #values / 2
        return ("%.3f/%.3f"):format((values[middle] + values[middle+1]) / 2, values[math.ceil(#values * 0.95)])
    end
    if single then
        print(("metres=%s active=%s"):format(distance, stats(samples[3])))
        return
    end
    local delta = {}
    for i, elapsed in ipairs(samples[3]) do delta[i] = elapsed - samples[2][i] end
    local labels = fast and "metres=%s reference=%s optimized=%s delta=%s"
    if fast then
        print(labels:format(distance, stats(samples[2]), stats(samples[3]), stats(delta)))
        return
    end
    print(("metres=%s original=%s short=%s staggered=%s delta=%s")
        :format(distance, stats(samples[1]), stats(samples[2]), stats(samples[3]), stats(delta)))
end

return function(renderer, players, advance)
    -- Benchmark the active configuration alone, including clients using the GLB fallback.
    local single = arg[7] == "active"
    local fast = single or arg[7] == "fast" or arg[7] == "city"
    local spread = single or arg[7] == "spread" or arg[7] == "city"
    local sequence = single and {{3}} or fast and {{2,3}, {3,2}} or orders
    local distances = spread and {"20-36"} or {23, 24, 25, 26, 27.5, 28.5, 29, 30, 31, 32.5, 35}
    if fast and not spread then distances = {14, 16, 18, 20, 22, 23, 24, 25, 26, 27.5, 28.5, 29, 30, 31, 32.5, 35} end
    local w, h = window.size()
    local pitch = -0.5
    local camera = spread and 28 / math.cos(pitch) or 23
    if spread then
        for _, p in ipairs(players) do
            p.z = p.z * 8 / 3.85
            p.range = math.sqrt(p.x^2 + (28 + p.z)^2)
        end
    end
    local function actors(frame, distance)
        for _, p in ipairs(players) do p.avatar:draw(renderer, p, frame / 60, p.range or distance) end
    end
    local function draw(frame, distance, mode)
        -- ID 72 selects a common phase of 0.498, isolating the cost of synchronising short fades.
        for _, p in ipairs(players) do
            p.avatar.lodId = (fast or mode == 3) and p.id or mode == 2 and 72 or nil
            p.avatar.referenceLod = not fast or mode == 2
        end
        local start = clock.now()
        window.begin()
        overlay.clear(0x243b42)
        if spread then
            renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 24, 0.85, 2)
            actors(frame, distance)
            renderer:endShadow()
        end
        renderer:studio(camera, 0.85, 26, w / 2, h / 2, spread, pitch)
        actors(frame, distance)
        renderer:finish()
        window.finish()
        assert(window.syncGPU())
        return (clock.now() - start) * 1000
    end
    local samples = {}
    for _, distance in ipairs(distances) do samples[distance] = {{}, {}, {}} end
    for frame = 1, 30 + #distances * (spread and 120 or 42) do
        advance(players, frame)
        if frame == 30 then
            local deadline = clock.now() + 10
            if arg[7] == "parts" then
                for _, part in ipairs(players[1].avatar.parts) do
                    print(part.kind, part.key or "-", part.mesh:triangles(), part.mesh:distantTriangles(), part.transparent, part.variant)
                end
                return
            end
            for _, p in ipairs(players) do
                for _, part in ipairs(p.avatar.parts) do
                    while not part.mesh:lodReady() do assert(clock.now() < deadline) end
                end
                if not single then assert(p.avatar.parts[1].mesh:distantTriangles() > 0) end
            end
        end
        local distance = distances[(frame - 31) % #distances + 1]
        local order = sequence[math.floor((frame - 31) / #distances) % #sequence + 1]
        for _, mode in ipairs(order) do
            local elapsed = draw(frame, distance, mode)
            if frame > 30 then table.insert(samples[distance][mode], elapsed) end
        end
    end
    for _, distance in ipairs(distances) do report(distance, samples[distance], fast, single) end
end
