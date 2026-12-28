-- Eight subpixel steps. Three large changes at the same pixel suggest two surfaces fighting for depth.
local failed = {}
local function sweep(path, frame, name, x, y, z, tx, ty, tz, fov)
    local file = path .. "/coastline-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local previous, counts, repeated, moved = nil, {}, 0, false
    local width, height = window.renderSize()
    for i = 0, 7 do
        local dx, dz = 0.000028*i, 0.000022*i
        frame(x+dx, y, z+dz, tx+dx, ty, tz+dz, fov)
        assert(window.screenshot(file))
        window.finish()
        local stream = assert(io.open(file, "rb"))
        local pixels = stream:read("*a")
        stream:close()
        assert(os.remove(file))
        assert(#pixels == 4*width*height)
        if previous then
            moved = moved or pixels ~= previous
            for j = 1, #pixels, 4 do
                local r, g, b = pixels:byte(j, j+2)
                local a, u, v = previous:byte(j, j+2)
                if math.max(math.abs(r-a), math.abs(g-u), math.abs(b-v)) > 40 then
                    counts[j] = (counts[j] or 0)+1
                    if counts[j] == 3 then repeated = repeated+1 end
                end
            end
        end
        previous = pixels
    end
    print(("Flicker %-15s %4d / %d pixels"):format(name, repeated, width*height))
    assert(moved, "No visible camera movement in " .. name)
    if repeated >= width*height/10000 then failed[#failed+1] = name end
end

return function(stage, load, frame, path)
    load(stage.shops, 0)
    sweep(path, frame, "window", -10.21,1.67,6.05, -5.84,2.14,-0.4, 42)
    sweep(path, frame, "blade", -14.35,1.68,2.48, -9.76,2.74,0.46, 45)
    sweep(path, frame, "passage", -0.24,1.65,2.73, -1.23,2.78,-6.39, 66)
    sweep(path, frame, "roof", 16.12,15.85,23.88, 1.82,6.85,-4.83, 39)
    sweep(path, frame, "yard", 16.3,4.3,-26.4, 4.42,4.17,-10.02, 45)
    load(stage.homes, 0)
    sweep(path, frame, "thatch", -13.1,1.68,14.9, -7.71,3.48,-1.52, 36)
    sweep(path, frame, "cape", 19.48,1.68,15.21, 27.21,3.3,-2.47, 33)
    sweep(path, frame, "entry", 16.26,2.04,15.72, 10.5,3.5,-2.63, 36)
    sweep(path, frame, "clipped gable", -1.021,5.06,-17.29, -7.52,4.27,-9.41, 58)
    sweep(path, frame, "pediment", 29.26,2.17,4.88, 27.1,2.61,0, 41)
    load(stage.lane, 0)
    sweep(path, frame, "party walls", -5.42,1.68,-16.38, -1.926,3.73,-4.1, 56)
    sweep(path, frame, "quarter turn", -2.674,1.68,6.647, -11.951,2.52,-0.7, 42)
    sweep(path, frame, "roof joints", -3.72,18.16,-11.03, 0.513,8.35,1.9, 54)
    for detail, distance in ipairs({61, 138, 250}) do
        local fov = math.deg(2*math.atan(10/distance))
        load(stage.shops, detail)
        sweep(path, frame, "town LOD " .. detail, -9,7,distance, -1,5,0, fov)
        load(stage.homes, detail)
        sweep(path, frame, "street LOD " .. detail, 12,5,distance, 2,4,0, fov)
    end
    assert(#failed == 0, "Flicker check failed: " .. table.concat(failed,", "))
    print("PASS coastline flicker")
end
