local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local Zones = require("games.linden.closet.zones")

-- Follow appliques up close through stride, sprint and seat, on slim and full figures:
-- check3d appliques [body] [smallest and largest size as 1 or 9].
local body, size = tonumber(arg[3] or 1), tonumber(arg[4])
local garments = {{"coat", 49, 7}, {"coat", 163, 4}, {"top", 60, 10}, {"dress", 104, 2}}
local views = {
    {0.2, 1.24}, {3.0, 1.24}, {0.4, 1.24, speed = 1.55, lead = 57}, {2.8, 1.24, speed = 1.55, lead = 57},
    {0.4, 1.24, speed = 5.8, lead = 73}, {2.8, 1.24, speed = 7.6, lead = 84},
    {0.5, 0.80, seated = true}, {2.7, 0.80, seated = true},
}

window.open(#views * 320, #garments * 320, "Applikationen", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build"))
local renderer = Renderer.new(1024, require("engine.client.shader"))

local function sewn(slot, cut, motif)
    local finish = {}
    for i, place in ipairs(Finish.places) do
        local wanted = place[1] == "front" and 13 + motif % 3 or motif
        if Zones.takes(slot, cut, place[1], wanted) then finish[place[1]] = {motif = wanted, color = 4 * i, cloth = 1} end
    end
    return Finish.encode(finish)
end

Studio.sheet(renderer, ("appliques-%d%s"):format(body, size and "-" .. size or ""), #views, #garments, function(p, i)
    local look, garment, view = Look.neutral(), garments[math.ceil(i / #views)], views[(i - 1) % #views + 1]
    local slot, cut, motif = unpack(garment)
    look.body, look.hair, look.outfit, look.trousers, look.shoes = body, 1, 8, 8, 4
    if slot ~= "dress" then look.top, look.bottom = 20, 26 end
    look[slot], look[slot .. "Color"], look[Finish.field[slot]] = cut, 14, sewn(slot, cut, motif)
    if size then
        look.build, look.fullness, look.armSize, look.hipWidth, look.belly = size, size, size, size, size
    end
    p.yaw, p.tilt, p.id, p.speed, p.lead = view[1], 0, 1, view.speed or 0, view.lead
    p.state.look, p.state.walk, p.state.sitting = Look.encode(look), 1, view.seated
    return 3.4, body == 2 and view[2] - 0.08 or view[2], 3
end)
print(("PASS appliques | body %d, stride, sprint and seat"):format(body))
