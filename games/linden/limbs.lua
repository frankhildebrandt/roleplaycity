local Limbs = {}

local function upperArm(style)
    local g = Geometry.new()
    g:oval(0, 0, 0, 0.097, 0.102, 0.103, 10, style.jacket)
    g:tube(0, 0.01, 0, 0, -0.3, 0, 0.099, 0.079, 9, style.jacket)
    g:oval(0, -0.30, 0, 0.078, 0.079, 0.079, 8, style.jacket)
    g:upload()
    return g
end

local function forearm(style)
    local g = Geometry.new()
    g:tube(0, 0, 0, 0, -0.254, 0, 0.081, 0.066, 9, style.jacket)
    g:tube(0, -0.217, 0, 0, -0.263, 0, 0.073, 0.069, 9, style.trim)
    g:oval(0, -0.308, 0, 0.061, 0.072, 0.046, 8, style.skin)
    for i = 0, 3 do
        g:oval((i - 1.5) * 0.026, -0.356, 0, 0.016, 0.048 - math.abs(i - 1.5) * 0.01, 0.023, 7, style.skin)
    end
    g:upload()
    return g
end

local function thigh(style)
    local g = Geometry.new()
    g:tube(0, 0.01, 0, 0, -0.394, 0, 0.111, 0.087, 9, style.pants)
    g:oval(0, -0.39, 0, 0.089, 0.089, 0.088, 8, style.pants)
    g:upload()
    return g
end

local function shin(style)
    local g = Geometry.new()
    g:tube(0, 0, 0, 0, -0.37, 0, 0.091, 0.071, 9, style.pants)
    g:tube(0, -0.315, 0, 0, -0.38, 0, 0.082, 0.078, 9, 0x2a3241)
    g:oval(0, -0.391, -0.044, 0.098, 0.082, 0.161, 9, 0xe2d6c3)
    g:box(0, -0.448, -0.046, 0.181, 0.047, 0.289, 0xfff0d7)
    g:upload()
    return g
end

function Limbs.new(style)
    return {arm = upperArm(style), hand = forearm(style), thigh = thigh(style), shin = shin(style)}
end

-- Keep the elbow and knee aligned with the parent bone in the renderer's Z, X, Y rotation order.
local function endpoint(length, pitch, roll, c, s)
    local dx = length * math.sin(roll)
    local dz = -length * math.cos(roll) * math.sin(pitch)
    return dx * c + dz * s, -length * math.cos(roll) * math.cos(pitch), -dx * s + dz * c
end

function Limbs.draw(bones, renderer, p, hip, swing, breath, side)
    local c, s = math.cos(p.yaw), math.sin(p.yaw)
    local dx, dz = c * side, -s * side
    local x, y, z = p.x + 0.247 * dx, hip + 0.435 + breath, p.z + 0.247 * dz
    local wave = side == -1 and math.min(1, p.state.wave * 5, (2 - p.state.wave) * 5) or 0
    local roll = side * (0.094 + wave * 1.21)
    local angle = -side * swing - 0.09 + 0.31 * wave
    local rest = p.state.sitting and (1 - wave) or 0
    angle = angle + 0.37 * rest
    renderer:draw(bones.arm, x, y, z, p.yaw, angle, roll)
    local ex, ey, ez = endpoint(0.3, angle, roll, c, s)
    local wrist = side * (0.05 + (2.91 + math.sin(p.state.wave * 14) * 0.37) * wave)
    local elbow = angle + 0.24 - wave * 0.63 + 0.89 * rest
    renderer:draw(bones.hand, x + ex, y + ey, z + ez, p.yaw, elbow, wrist)

    local lift = math.max(0, side * math.cos(p.phase)) * math.min(1, p.speed / 4)
    local pitch = p.state.sitting and 1.28 or side * swing + 0.22 * lift
    x, z = p.x + 0.112 * dx, p.z + 0.112 * dz
    renderer:draw(bones.thigh, x, hip, z, p.yaw, pitch, 0)
    local kx, ky, kz = endpoint(0.39, pitch, 0, c, s)
    local knee = p.state.sitting and 0 or pitch - 0.72 * lift
    renderer:draw(bones.shin, x + kx, hip + ky, z + kz, p.yaw, knee, 0)
end

return Limbs
