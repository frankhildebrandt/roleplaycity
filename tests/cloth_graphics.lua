local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1560, 1000, "Stofffall", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
if arg[3] == "fade" then return require("tests.lod_fade")(renderer) end
if arg[3] == "arrivals" then return require("tests.crop_arrivals")(renderer) end
if arg[3] == "crops" then return require("tests.crop_timing") end
if arg[3] == "pixels" then return require("tests.cloth_pixels")(renderer) end
if arg[3] == "reel" then return require("tests.cloth_reel")(renderer, arg[4] or "top=16,bottom=60") end

local slot = arg[3]
local top, cut = tonumber(slot), tonumber(arg[4] or "60")
assert(top or slot == "dress" or slot == "coat" or slot == "costume", "Expected top ID, dress, coat or costume")
assert(not top or top >= 2 and top <= Look.limits.top)
assert(cut and cut >= 2 and cut <= Look.limits[top and "bottom" or slot])
if arg[5] == "crowd" then return require("tests.skirt_crowd")(renderer, assert(top), cut) end
local fitting = arg[5] == "fit" or arg[5] == "lod"
if arg[5] == "lod" then
    require("tests.outfit_lod")(tonumber(arg[6]) or 35)
end

-- Match the same outfit at eye level, below each opening and across two different strides.
local views = fitting and {
    {0, 0}, {0.6, 8, carry = 1}, {2.35, 18}, {1.38, 0, speed = 5.8, lead = 73},
    {0.45, 0, speed = 1.55, lead = 57}, {2.1, 0, speed = 7.6, lead = 84},
    {-0.33, 5, wave = 1.1}, {0.45, -12, seated = true, focus = 0.62, distance = 6.4},
} or {
    {0, 0}, {1.38, 0}, {2.65, 26, focus = 0.99}, {0.33, 54, focus = 0.16},
    {0.5, 0, speed = 1.55, lead = 56}, {1.55, 0, speed = 5.8, lead = 84},
    {-0.34, 3, wave = 1.1, focus = 1.22}, {2.28, 12, seated = true, focus = 0.60, distance = 6.2},
}

for body = 1, 2 do
    local name = ("stoff-%s-%d-%d"):format(slot, cut, body)
    if fitting then name = name .. "-fit" end
    if arg[5] == "lod" then
        name = name .. "-lod-" .. (os.getenv("RPC_BODY_LOD") or "1") .. (os.getenv("RPC_OUTFIT_LOD") or "1")
            .. "-" .. (arg[6] or "35")
    end
    Studio.sheet(renderer, name, 4, 2, function(p, i)
        local look, view = Look.neutral(), views[i]
        look.body, look.hair, look.outfit, look.trousers = body, 59, 8, 8
        look.socks, look.shoes = 4, 4
        if top then
            look.top, look.bottom = top, cut
        else
            look[slot] = cut
            if slot == "coat" then look.top, look.bottom = 20, 26 end
        end
        if fitting then
            local size = i > 4 and 9 or 1
            look.build, look.fullness, look.armSize = size, size, size
            look.hipWidth, look.glutes, look.thighSize, look.calfSize, look.belly = size, size, size, size, size
        end
        p.yaw, p.tilt, p.id = view[1], math.rad(view[2]), 1
        p.speed, p.lead = view.speed or 0, view.lead
        p.state.look, p.state.walk = Look.encode(look), 1
        p.state.sitting, p.state.wave, p.state.carry = view.seated, view.wave or 0, view.carry
        local scale = body == 1 and 1.075 or 1
        return (view.distance or view.focus and 4.65 or 8.2) * scale, (view.focus or 0.84) * scale, 3
    end)
end
print("PASS cloth | both rigs, walk, run, raised arm and seat")
