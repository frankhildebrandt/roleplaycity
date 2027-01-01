local Series = require("games.linden.photos.series")
local Tape = require("engine.client.tape")
local quality = require("games.linden.photos.quality")
local Exposure = {}
local widths = {1920,3840,7680}

-- A quick shot uses the current framebuffer. The finder can request a spatially sampled still.
function Exposure.new(quick, size, ultra, factor)
    local width = quick and 0 or widths[size]
    local sampling = not quick and ultra and window.photoTarget ~= nil
    return {quick=quick, width=width, sampling=sampling, factor=factor, done=0}
end

-- Keep the finder crop when the window is taller than 16:9.
local function field(camera)
    local w,h = window.size()
    local fraction = math.min(1, w/h*9/16)
    return math.deg(2 * math.atan(math.tan(math.rad(camera.fov)/2)*fraction))
end

-- Advance the world to the next pass. The server has to get there first, so a short series waits for it.
local function step(shot)
    local at = shot.series.seconds * shot.done / shot.count
    local ahead = shot.tape and at - (clock.now() - shot.tape.start) or 0
    if ahead > 0 then clock.sleep(math.ceil(1000 * ahead)) end
    local passed = at - shot.at
    shot.at, shot.time = at, shot.time + passed
    if shot.tape then shot.tape:play(at) end
    return passed
end

-- A developed picture collects its light on the graphics card and reads only the finished rasters back.
local function plan(shot, client, print)
    shot.series = Series.new(shot.width, shot.factor, print.values, print.focal, print.focus)
    shot.rasters, shot.count, shot.print = shot.count, shot.series.count, print
    if shot.series.seconds == 0 then return end
    shot.at, shot.step = 0, step
    if client.session.replication then shot.tape = Tape.new(client.session) end
end

-- "print" describes the development, see photos/print.lua. Without one the picture looks like the game.
function Exposure.prepare(shot, client, print)
    if not shot.sampling then return end
    local scene, camera = client.scene, client.scene.photoCamera
    if not shot.target then
        shot.target, shot.count = pictures.beginSamples(shot.width, print and 1 or shot.factor)
        if shot.target == 0 then shot.failed=true return end
        shot.camera, camera.field = camera, field(camera)
        if print then plan(shot, client, print) end
        scene:configure(quality(client.settings, true))
        if scene.lens then scene.lens.eye = nil end
        scene.still = shot
    end
    if not window.photoTarget(shot.target, true) then shot.failed=true return end
    if shot.series then shot.print:pass(scene.renderer, camera, shot.series, Series.pass(shot.series, shot.done))
    else camera.sampleX, camera.sampleY = pictures.shift() end
end

-- The rasters of a developed picture finish one after the other at the very end.
local function collected(shot)
    return not shot.series or shot.done >= shot.count - shot.rasters
end

function Exposure.expose(shot)
    if shot.failed then return end
    if not shot.sampling then
        shot.ok = pictures.save(shot.width)
    elseif shot.ready then
        if collected(shot) and not pictures.sample() then shot.failed=true return end
        shot.done = shot.done+1
        if shot.done == shot.count then shot.ok = true end
    end
end

function Exposure.release(shot)
    if shot.tape then shot.tape:close() end
    if shot.camera then
        if shot.print then shot.print:release(shot.camera) end
        shot.camera.field, shot.camera.sampleX, shot.camera.sampleY = nil, nil, nil
        if not shot.ok then pictures.cancel() end
    end
end

function Exposure.finish(shot)
    if shot.target then window.photoTarget(0) end
    return shot.failed or shot.ok ~= nil
end

return Exposure
