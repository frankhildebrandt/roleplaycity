-- Inspect six styles at once with the same lighting, camera and motion on both adult rigs.
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Torso = require("games.linden.character.torso")

local colors = {
    27, 1, 83, 54, 46, 28, 32, 4, 1, 2, 85, 24,
    25, 2, 56, 9, 13, 17, 26, 93,
    3, 47, 22, 2, 48, 102, 98, 3, 80, 104,
    2, 14, 30, 18, 35, 91,
}

local function model(p, body, slot, cut, view)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers, look.shoes = body, 3, 8, 8, 4
    look[slot], look[slot .. "Color"] = cut, colors[slot == "top" and cut - 67 or cut + 18]
    look.bottom, look.bottomColor = 67, 30
    p.id, p.yaw = 1, 0.14
    if view == "back" or view == "reverse" then p.yaw = math.pi + 0.23 end
    if view == "seat" then p.state.sitting, p.yaw = true, 0.69 end
    if view == "wave" then p.state.wave, p.yaw = 1.15, -0.5 end
    if view == "run" or view == "broad" then
        local broad = view == "broad"
        for _, field in ipairs(Torso.fields) do look[field[1]] = broad and field[2] or 1 end
        look.build, look.fitness, look.height = broad and 9 or 1, broad and 7 or 1, broad and 9 or 1
        p.lead, p.speed, p.yaw = 28 + cut % 3 * 6, broad and 2.4 or 4.9, broad and 0.48 or -0.54
    end
    if view == "layer" or view == "reverse" or view == "under" or view == "classic" then
        if slot == "top" then look.vest = 13 + cut % 6 else look.top = 81 + cut - 13 end
        if view == "classic" and slot == "top" then look.vest = 9 end
        look.vestColor, look.topColor = 48, 2
        if view == "layer" or view == "reverse" then look.coat, look.coatColor = 117, 28 end
    end
    if slot == "vest" and view == "crop" then look.top, look.topColor = 8, 48 end
    if view == "coat" then look.coat, look.coatColor = 117, 28 end
    p.state.look = Look.encode(look)
    assert(Look.decode(p.state.look)[slot] == cut)
    local scale = Stature.scale(body, look.height)
    local target = body == 1 and 1.25 or 1.15
    if view == "collar" then return 1.74 * scale, (target + 0.168) * scale, 0 end
    if p.state.sitting then target = target - Stature.seatDrop(body, scale) end
    return 3.70 * scale, target * scale, 0
end

assert(os.ensureDirectory("build"))
local large = arg[3] == "collar" or arg[4] ~= nil
window.open(large and 2160 or 1440, large and 960 or 640, "Hansekontor", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local views = {"front", "back", "run", "seat", "broad", "wave", "layer"}
for _, view in ipairs(arg[3] and {arg[3]} or views) do
    for _, first in ipairs(arg[4] and {tonumber(arg[4])} or {68, 74, 80, 86, 92, 13}) do
        local slot = first < 68 and "vest" or "top"
        Studio.sheet(renderer, "herrenkontor-" .. view .. "-" .. first, 6, 2, function(p, i)
            return model(p, i <= 6 and 1 or 2, slot, first + (i - 1) % 6, view)
        end)
    end
end
print("PASS Hansekontor | shirts and undershirts on both rigs")
