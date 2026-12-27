local Avatar = {}
Avatar.__index = Avatar

local styles = {
    {jacket = 0xc7683b, trim = 0x983f2e, skin = 0xde9d78, hair = 0x57372c, pants = 0x33465a, cap = 0x294e53},
    {jacket = 0x287e81, trim = 0x23505b, skin = 0xbf7957, hair = 0x412c2a, pants = 0x393d50},
    {jacket = 0xe7ab46, trim = 0xb86c32, skin = 0x955d44, hair = 0x302724, pants = 0x444655, cap = 0x823d33},
    {jacket = 0x855b89, trim = 0x604671, skin = 0xf6be99, hair = 0x974f31, pants = 0x47586d},
}

local function head(g, style)
    local hair, skin = style.hair, style.skin
    g:tube(0, 0.46, 0, 0, 0.63, 0, 0.087, 0.082, 9, skin)
    g:oval(0, 0.73, -0.02, 0.162, 0.21, 0.171, 12, skin)
    g:oval(0, 0.81, 0.012, 0.178, 0.158, 0.18, 12, hair)
    g:oval(0, 0.716, 0.081, 0.151, 0.135, 0.115, 10, hair)
    for _, s in ipairs({-1, 1}) do
        g:oval(0.152 * s, 0.702, -0.005, 0.033, 0.046, 0.034, 7, skin)
        g:oval(0.063 * s, 0.712, -0.175, 0.015, 0.021, 0.011, 8, 0x342527)
        g:box(s * 0.065, 0.751, -0.175, 0.06, 0.012, 0.012, hair, -s * 0.27)
    end
    g:oval(0, 0.677, -0.189, 0.024, 0.027, 0.021, 7, skin)
    g:box(0, 0.613, -0.161, 0.058, 0.011, 0.01, 0x894637)
    if style.cap then
        g:oval(0, 0.857, 0, 0.193, 0.146, 0.207, 12, style.cap)
        g:tube(0, 0.803, 0, 0, 0.869, 0, 0.198, 0.201, 12, style.cap)
        g:oval(0, 0.807, -0.16, 0.185, 0.021, 0.155, 12, style.cap)
        g:oval(0, 1.002, 0, 0.023, 0.016, 0.023, 6, 0xe6be7e)
    else
        g:oval(0, 0.964, 0.088, 0.12, 0.118, 0.123, 10, hair)
        g:oval(-0.09, 0.82, -0.124, 0.093, 0.071, 0.068, 9, hair)
    end
end

local function body(style)
    local g = Geometry.new()
    g:oval(0, 0.037, 0, 0.217, 0.149, 0.148, 10, style.pants)
    g:tube(0, 0.013, 0, 0, 0.458, 0, 0.207, 0.239, 10, style.jacket)
    g:oval(0, 0.46, 0, 0.251, 0.099, 0.19, 10, style.jacket)
    g:tube(0, 0.005, 0, 0, 0.06, 0, 0.207, 0.211, 10, style.trim)
    g:oval(0, 0.487, 0.115, 0.242, 0.121, 0.153, 10, style.trim)
    g:oval(0, 0.501, 0.113, 0.233, 0.117, 0.142, 10, style.jacket)
    g:box(0, 0.282, -0.211, 0.03, 0.47, 0.035, style.trim, 0, -0.074)
    g:box(-0.124, 0.36, -0.182, 0.069, 0.033, 0.022, 0xffe6aa, 0.49)
    head(g, style)
    g:upload()
    return g
end

local function arm(style)
    local g = Geometry.new()
    g:oval(0, 0, 0, 0.097, 0.102, 0.103, 10, style.jacket)
    g:tube(0, 0.01, 0, 0, -0.31, 0.008, 0.099, 0.079, 9, style.jacket)
    g:tube(0, -0.282, 0.005, 0, -0.554, -0.045, 0.083, 0.067, 9, style.jacket)
    g:tube(0, -0.518, -0.04, 0, -0.57, -0.054, 0.073, 0.069, 9, style.trim)
    g:oval(0, -0.614, -0.064, 0.064, 0.089, 0.061, 8, style.skin)
    g:upload()
    return g
end

local function leg(style)
    local g = Geometry.new()
    g:tube(0, 0.01, 0, 0, -0.398, -0.02, 0.111, 0.087, 9, style.pants)
    g:tube(0, -0.38, -0.019, 0, -0.762, 0, 0.091, 0.071, 9, style.pants)
    g:tube(0, -0.705, 0, 0, -0.77, 0, 0.082, 0.078, 9, 0x2a3241)
    g:oval(0, -0.781, -0.044, 0.098, 0.082, 0.161, 9, 0xe2d6c3)
    g:box(0, -0.838, -0.046, 0.181, 0.047, 0.289, 0xfff0d7)
    g:upload()
    return g
end

function Avatar.new(id)
    local style = styles[(id - 1) % #styles + 1]
    return setmetatable({body = body(style), arm = arm(style), leg = leg(style)}, Avatar)
end

function Avatar:draw(renderer, p, time)
    local strength = math.min(1, p.speed / 3.25)
    local swing = math.sin(p.phase) * strength * (0.32 + p.speed * 0.044)
    local y = 0.863 + math.abs(math.sin(p.phase)) * 0.039 * strength
    local breath = math.sin(time * 2.45 + p.id) * 0.006
    renderer:draw(self.body, p.x, y + breath, p.z, p.yaw + swing * 0.12, -0.009 * p.speed, 0)
    local c, s = math.cos(p.yaw), math.sin(p.yaw)
    for _, side in ipairs({-1, 1}) do
        local dx, dz = c * side, -s * side
        local roll, angle = side * 0.089, -side * swing
        if p.wave > 0 and side == -1 then
            local ease = math.min(1, p.wave * 5, (2 - p.wave) * 5)
            roll, angle = -ease * (2.37 + math.sin(p.wave * 14) * 0.23), 0.14
        end
        renderer:draw(self.arm, p.x + 0.247 * dx, y + 0.435 + breath, p.z + 0.247 * dz, p.yaw, angle, roll)
        renderer:draw(self.leg, p.x + 0.112 * dx, y, p.z + 0.112 * dz, p.yaw, side * swing, 0)
    end
end

return Avatar
