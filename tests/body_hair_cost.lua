local Avatar = require("games.linden.avatar")
local BodyHair = require("games.linden.character.body_hair")
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local figures, frames, warmup = 12, 90, 12

window.open(1280, 800, "Körperhaare · Kosten", true)
window.limit(0)
assert(not window.visible())
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- The same figures in the same clothes. Only the hair differs.
local function code(i, form, length)
    local look = Look.neutral()
    look.body, look.outfit, look.trousers, look.socks, look.shoes, look.bra, look.briefs = i % 2 + 1, 8, 8, 4, 4, 14, 5
    look.dye, look.briefsColor = 1, i
    for _, area in ipairs(BodyHair.areas) do
        look[area.form], look[area.length] = form, form > 1 and length or 1
    end
    return Look.encode(look)
end
local function median(samples)
    table.sort(samples)
    return samples[math.ceil(#samples / 2)], samples[math.ceil(#samples * 0.95)]
end

local cases = {{"ohne", 1, 1}, {"natürlich", 5, 3}, {"längste", 5, 6}}

-- Growing happens once per outfit, on top of fitting the clothes.
for _, case in ipairs(cases) do
    local name, form, length = unpack(case)
    local fit, grow = {}, {}
    for i = 1, 24 do
        local look = Look.decode(code(i, form, length))
        local start = clock.now()
        local pose, parts = Wardrobe.fit(look)
        local dressed = clock.now()
        Wardrobe.grow(look, pose, parts)
        if i > 4 then fit[#fit + 1], grow[#grow + 1] = (dressed - start) * 1000, (clock.now() - dressed) * 1000 end
    end
    print(("%-10s  fit %7.2f ms   grow median %7.2f ms   p95 %7.2f ms"):format(name, median(fit), median(grow)))
end

-- Draw a crowd in reach of the near meshes. Swap the order on every frame.
local crowds = {}
for n, case in ipairs(cases) do
    local crowd = {samples = {}}
    for i = 1, figures do
        crowd[i] = {avatar = Avatar.new(), player = {id = i, speed = 0, yaw = 0.2 * i, x = 0, z = 0,
            state = {wave = 0, look = code(i, case[2], case[3])}}}
    end
    crowds[n] = crowd
end
for frame = 1, warmup + frames do
    for offset = 1, #cases do
        local crowd = crowds[(frame + offset) % #cases + 1]
        window.syncGPU()
        local start = clock.now()
        window.begin()
        for i, one in ipairs(crowd) do
            one.avatar:studioShadow(renderer, one.player, frame / 60, 1, 2.6)
            renderer:studio(5.2, 0.93, 26, ((i - 1) % 6 + 0.5) * 213, (math.floor((i - 1) / 6) + 0.5) * 400, true)
            one.avatar:draw(renderer, one.player, frame / 60)
            renderer:finish()
        end
        window.finish()
        window.syncGPU()
        if frame > warmup then crowd.samples[#crowd.samples + 1] = (clock.now() - start) * 1000 end
    end
end
for n, crowd in ipairs(crowds) do
    print(("%-10s  %d figures   frame median %7.2f ms   p95 %7.2f ms"):format(cases[n][1], figures, median(crowd.samples)))
end
