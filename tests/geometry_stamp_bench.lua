-- Run each address in a fresh process. The first draw includes building the templates on its own path.
local function report(label, samples)
    local function quantile(field, fraction)
        local values = {}
        for i, sample in ipairs(samples) do values[i] = sample[field] end
        table.sort(values)
        return values[math.ceil(#values*fraction)]
    end
    local fmt = "%s first %.3f ms | median CPU %.3f, p95 %.3f, wall %.3f, smooth %.3f ms | %d bytes reserved"
    print(fmt:format(label, samples.first, quantile("cpu",.5), quantile("cpu",.95),
        quantile("wall",.5), quantile("smooth",.5), samples.bytes))
end

local function measure(build, cell, items, level)
    local plain, cached = {}, {}
    local function sample(i, list)
        local g, cpu, wall, smooth = build(cell, items, level, list == cached)
        if i == -4 then list.first, list.bytes = cpu, storage(g) end
        if i > 0 then list[i] = {cpu=cpu, wall=wall, smooth=smooth} end
        return g
    end
    print(cell.houses[1].address, items and "cycles" or "all furniture", "LOD", level)
    print("sample,triangles,CPU_ms,stamp_CPU_ms,wall_ms,stamp_wall_ms,smooth_ms,stamp_smooth_ms")
    for i = -4, 31 do
        if i%4 == 0 then collectgarbage("collect") end
        collectgarbage("stop")
        local a, b
        if i%2 == 0 then a, b = sample(i, plain), sample(i, cached)
        else b, a = sample(i, cached), sample(i, plain) end
        collectgarbage("restart")
        compare(a, b)
        if i > 0 then
            local p, c = plain[i], cached[i]
            print(("%d,%d,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f"):format(
                i, a:triangles(), p.cpu, c.cpu, p.wall, c.wall, p.smooth, c.smooth))
        end
    end
    report("Lua", plain)
    report("stamp", cached)
end

return function(build, cell, selected)
    for level = 0, 1 do measure(build, cell, selected, level) end
    measure(build, cell, nil, 0)
end
