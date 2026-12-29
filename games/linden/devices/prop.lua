local cache = {}

-- A distant player sees only the casing and generic glass. No private UI text enters the world.
local function model(mode)
    local tablet = mode == 2
    local g = Geometry.new()
    local w, h = tablet and 0.256 or 0.082, tablet and 0.168 or 0.162
    g:box(0, 0, 0, w, h, 0.011, 0x253741)
    g:box(0, 0, -0.006, w - 0.004, h - 0.004, 0.002, 0x42565b)
    if mode ~= 3 then
        g:box(0, 0, 0.006, w - 0.007, h - 0.009, 0.002, 0x4ca3b1)
        g:box(0, 0.022, 0.007, w - 0.013, 0.076, 0.002, 0x8dbdc7)
        g:box(0, -0.059, 0.007, 0.03, 0.003, 0.002, 0xd4e7e4)
    end
    for i = 1, 2 do
        g:box(w / 2 - 0.014, h / 2 - i * 0.014, -0.008, 0.011, 0.011, 0.003, 0x0d1523)
    end
    g:upload()
    return g
end

return function(renderer, pose, grip)
    if not grip:occupied(1) then return end
    local mode = grip.tablet > grip.amount / 2 and 2 or grip.ear > grip.amount / 2 and 3 or 1
    cache[mode] = cache[mode] or model(mode)
    renderer:attach(cache[mode], pose, "hand_r", unpack(grip.mount))
end
