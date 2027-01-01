local Weapons = require("games.linden.combat.weapons")
local Control = {}
local pi = math.pi
local beside, turned, renewal = 0.42, 0.012, 0.4

local function heading(camera)
    return (pi - camera.yaw) % (2 * pi) - pi, -camera.pitch
end

local function angles(yaw, pitch)
    return ("%d %d"):format(math.floor(yaw * 1000 + 0.5), math.floor(pitch * 1000 + 0.5))
end

-- Repeat a steady aim now and then. The server lowers the weapon of a client that stays silent.
local function raise(aim, camera, now, dispatch)
    local yaw, pitch = heading(camera)
    local since = now - (aim.sent or -1)
    local moved = not aim.sent or math.abs((yaw - aim.yaw + pi) % (2 * pi) - pi) + math.abs(pitch - aim.pitch) > turned
    if since < 1 / 20 or not moved and since < renewal then return end
    aim.sent, aim.yaw, aim.pitch = now, yaw, pitch
    dispatch("app arm aim " .. angles(yaw, pitch))
end

-- Describe the line through the crosshair by the point where it passes the shooter, in centimetres.
local function strike(camera, dispatch)
    local yaw, pitch = heading(camera)
    local side = camera.inside and 0 or camera.side or 0
    local rise = camera.inside and camera.height or math.max(1.3, camera.height - 0.22)
    dispatch(("app arm strike %s %d %d"):format(angles(yaw, pitch), math.floor(side * 100 + 0.5), math.floor(rise * 100 + 0.5)))
end

function Control.lower(camera, dispatch)
    if not camera.aim then return end
    camera.aim = nil
    dispatch("app arm lower")
end

-- Hold the right mouse button to raise the drawn weapon and press the left one to attack.
function Control.update(camera, me, dispatch)
    local weapon = me and me.state and Weapons[me.state.weapon]
    if not weapon then camera.aim = nil return end
    if input.mouse(1) then
        camera.aim = camera.aim or {}
        raise(camera.aim, camera, clock.now(), dispatch)
    else
        Control.lower(camera, dispatch)
    end
    if input.clicked(0) and (me.state.aim or not weapon.range) then strike(camera, dispatch) end
end

-- Look past the right shoulder while a pistol is raised, so that its owner does not hide the target.
function Control.shoulder(camera, state, now)
    local dt = math.min(0.1, now - (camera.shouldered or now))
    camera.shouldered = now
    local weapon = state.aim and Weapons[state.weapon]
    local target = weapon and weapon.range and beside or 0
    camera.side = target + ((camera.side or 0) - target) * math.exp(-12 * dt)
    if target == 0 and camera.side < 0.005 then camera.side = nil end
end

return Control
