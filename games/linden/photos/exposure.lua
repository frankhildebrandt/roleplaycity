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

function Exposure.prepare(shot, client)
    if not shot.sampling then return end
    local scene, camera = client.scene, client.scene.photoCamera
    if not shot.target then
        shot.target, shot.count = pictures.beginSamples(shot.width, shot.factor)
        if shot.target == 0 then shot.failed=true return end
        shot.camera, camera.field = camera, field(camera)
        scene:configure(quality(client.settings, true))
        if scene.lens then scene.lens.eye = nil end
        scene.still = shot
    end
    if not window.photoTarget(shot.target, true) then shot.failed=true return end
    camera.sampleX, camera.sampleY = pictures.shift()
end

function Exposure.expose(shot)
    if shot.failed then return end
    if not shot.sampling then
        shot.ok = pictures.save(shot.width)
    elseif shot.ready then
        if not pictures.sample() then shot.failed=true return end
        shot.done = shot.done+1
        if shot.done == shot.count then shot.ok = true end
    end
end

function Exposure.release(shot)
    if shot.camera then
        shot.camera.field, shot.camera.sampleX, shot.camera.sampleY = nil, nil, nil
        if not shot.ok then pictures.cancel() end
    end
end

function Exposure.finish(shot)
    if shot.target then window.photoTarget(0) end
    return shot.failed or shot.ok ~= nil
end

return Exposure
