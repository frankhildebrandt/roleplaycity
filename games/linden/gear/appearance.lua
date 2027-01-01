local Goods = require("games.linden.economy.goods")
-- Plain boxes until the finished models arrive. Both functions draw once per pass and keep no state of the caller.
local Appearance = {}
local field, colors = 0.08, {food = 0xb88a54, shopping = 0xe6dcc4, holster = 0x2c2622}
-- Beside, above and behind the feet, in metres.
local places = {back = {0, 1.0, 0.24}, hip = {0.2, 0.85, 0}, left = {-0.36, 0.45, 0}, right = {0.36, 0.45, 0}}
local cache = {}

local function model(id)
    if not cache[id] then
        local good, mesh = Goods[id], Geometry.new()
        local w, h = good.w * field, good.h * field
        mesh:box(0, h / 2, 0, w, h, math.min(w, 0.18), colors[id] or 0x39434c)
        mesh:upload()
        cache[id] = mesh
    end
    return cache[id]
end

-- Draw everything a person wears and holds. "state.gear" names one article for each of back, hip, left and right.
function Appearance.wear(renderer, pose, motion, look, state, distance)
    if state.sitting or state.climb or state.ragdoll or state.depth then return end
    local c, s = math.cos(motion.yaw), math.sin(motion.yaw)
    for place, id in pairs(state.gear) do
        local x, y, z = unpack(places[place])
        renderer:draw(model(id), motion.x + x*c + z*s, motion.ground + motion.offset + y, motion.z + z*c - x*s, motion.yaw, 0, 0)
    end
end

-- Draw a bag that lies on the floor at this height.
function Appearance.lying(renderer, id, x, y, z, yaw, distance)
    renderer:draw(model(id), x, y, z, yaw, 0, 0)
end

return Appearance
