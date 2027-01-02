local cache = {}

-- A distant player sees only the casing, the radio pulse of Fordham and generic glass. No private UI text enters the world.
local function model(mode)
    local tablet = mode == 2
    local g = Geometry.new()
    local w, h = tablet and 0.256 or 0.082, tablet and 0.168 or 0.162
    g:box(0, 0, 0, w, h, 0.011, 0x2b2c33)
    g:box(0, 0, -0.006, w - 0.004, h - 0.004, 0.002, 0x4a4b54)
    if mode ~= 3 then
        g:box(0, 0, 0.006, w - 0.007, h - 0.009, 0.002, 0x3c3a68)
        g:box(0, 0.022, 0.007, w - 0.013, 0.076, 0.002, 0xc98a72)
        g:box(0, -0.059, 0.007, 0.03, 0.003, 0.002, 0xf1e2c8)
    end
    for i = 1, 2 do
        g:box(w / 2 - 0.014, h / 2 - i * 0.014, -0.008, 0.011, 0.011, 0.003, 0x0d1523)
    end
    for i, y in ipairs({-0.004, 0.006, -0.002, 0.003}) do
        g:box(i * 0.006 - 0.015, y, -0.0072, 0.003, 0.014, 0.001, 0xd5c8ae)
    end
    g:upload()
    return g
end

-- The receiver of a public telephone: two caps on a handle.
local function receiver()
    local g = Geometry.new()
    g:box(0, 0, -0.004, 0.032, 0.2, 0.022, 0x171817)
    for _, side in ipairs({-1, 1}) do g:box(0, side*0.082, 0.014, 0.056, 0.056, 0.026, 0x171817) end
    g:upload()
    return g
end

return function(renderer, pose, grip)
    if not grip:occupied(1) then return end
    local mode = grip.tablet > grip.amount / 2 and 2 or grip.ear > grip.amount / 2 and 3 or 1
    if mode == 3 and grip.receiver then mode = "receiver" end
    cache[mode] = cache[mode] or (mode == "receiver" and receiver or model)(mode)
    renderer:attach(cache[mode], pose, "hand_r", unpack(grip.mount))
end
