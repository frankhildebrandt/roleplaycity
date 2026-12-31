local Camera = {tilt = math.rad(70)}
local tangent = math.tan(math.rad(13))

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

function Camera.close(view)
    if view.camera then return view.camera.height / view.magnification < 1.65 end
    return view.zoom > 0.5
end

function Camera.reset(view, zoom)
    view.zoom, view.magnification = zoom, 1
    view.pitch, view.panX, view.panY = 0, 0, 0
    view.camera = nil
end

-- Keep the picker's ray and the portrait projection on the same optical axis.
function Camera.project(view, distance, target, height, cx, cy, h)
    local half = tangent / view.magnification
    view.camera = {distance=distance, target=target, cx=cx, cy=cy, pitch=view.pitch,
                   pixel=2*half/h, height=height, window=h}
    return math.deg(2*math.atan(half))
end

-- The camera of the next frame once the figure has turned. Framing follows the wrist or knee around.
function Camera.turned(view, yaw)
    local camera = view.camera
    local x, z = require("games.linden.editor.framing").shift(view, yaw)
    return {distance=camera.distance-z*view.zoom, target=camera.target, pitch=camera.pitch, pixel=camera.pixel,
            cx=camera.cx+x*view.zoom*camera.window/camera.height, cy=camera.cy, height=camera.height, window=camera.window}
end

-- Moving the principal point by the same ratio keeps the exact ray under the pointer.
local function zoom(view, x, y, wheel)
    local camera = view.camera
    if not camera or wheel == 0 then return end
    local old = view.magnification
    local scale = clamp(old * 1.12^wheel, camera.height/2.8, camera.height/0.14)
    view.panX = view.panX + (x-camera.cx)*(1-scale/old)
    view.panY = view.panY + (y-camera.cy)*(1-scale/old)
    view.magnification = scale
end

-- A short left click places ink on release. With shift it sets a further stencil. Once a drag starts, crossing a panel cannot place it.
function Camera.control(studio, x, y)
    local view, drag = studio.editor.preview, studio.editor.drag
    if not drag then
        local button = input.clicked(1) and 1 or input.clicked(2) and 2 or input.clicked(0) and 0
        if not button then return zoom(view, x, y, input.wheel()) end
        drag = {x=x, y=y, button=button, rotate=button == 1 or button == 0 and input.down(key.shift)}
        studio.editor.drag = drag
    end
    local dx, dy = x-drag.x, y-drag.y
    if drag.moved or dx*dx+dy*dy > 9 then
        drag.x, drag.y, drag.moved = x, y, true
        if drag.rotate then
            view.player.yaw = view.player.yaw + dx*0.01
            view.pitch = clamp(view.pitch+dy*0.006, -Camera.tilt, Camera.tilt)
        else
            view.panX, view.panY = view.panX+dx, view.panY+dy
        end
    end
    if input.mouse(drag.button) then return end
    studio.editor.drag = nil
    if drag.button ~= 0 or drag.moved then return end
    if drag.rotate then studio:add(drag.x,drag.y) else studio:place(drag.x,drag.y) end
end

return Camera
