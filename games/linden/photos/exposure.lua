local quality = require("games.linden.photos.quality")
local Exposure = {}
local widths = {1920,3840,7680}

-- A normal screenshot uses the exact current framebuffer. Only a deliberate Ultra shot supersamples.
function Exposure.new(quick, size, ultra)
    local width = quick and 0 or widths[size]
    local target = not quick and ultra and window.photoTarget and math.min(width,3840)
    return {quick=quick, width=width, target=target, left=target and 8 or 1}
end

function Exposure.prepare(shot, client)
    if not shot.target then return end
    if not shot.configured then
        local w,h = window.size()
        client.scene:configure(quality(client.settings, w/h, true))
        client.scene.lens.eye = nil
        shot.configured = true
    end
    assert(window.photoTarget(shot.target))
end

function Exposure.expose(shot)
    shot.left = shot.left-1
    if shot.left==0 then shot.ok = pictures.save(shot.width) end
end

function Exposure.finish(shot)
    if shot.target then assert(window.photoTarget(0)) end
    return shot.left==0
end

return Exposure
