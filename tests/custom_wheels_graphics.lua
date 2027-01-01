local Custom = require("games.linden.vehicles.custom")
local Panel = require("games.linden.ui.panel")
assert(os.ensureDirectory("build"))
window.open(1560, 1080, "Lindenholm · Felgen und Folien", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local width, height = window.size()
local palette = {0x61b8f5, 0xf3ab0d, 0x243958, 0x3c545e, 0xdf440e, 0xcebf9e, 0xb18a20, 0xa53c2b, 0x146970, 0xb40a32}

-- Each sample is a single upload. Keep the studio independent of fleet and player saves.
local function sheet(name, count, columns, build)
    local w, h = width/columns, height/math.ceil(count/columns)
    window.begin()
    overlay.clear(0x243b42)
    overlay.glow(width/2, height/2, width*0.9, height, 0x90a9ac)
    renderer:atmosphere(0.32,0.68,-0.65, 0,0,0,0,0)
    for i = 1, count do
        local mesh = Geometry.new()
        local label, distance, target, yaw, pitch = build(mesh, i, palette[(i-1)%#palette+1])
        assert(mesh:triangles() > 0)
        mesh:upload()
        local x, y = ((i-1)%columns+0.5)*w, (math.floor((i-1)/columns)+0.5)*h
        renderer:beginShadow(0,0, 0.47,0.77,-0.81, 2.8,target,3)
        renderer:draw(mesh, 0,0,0, yaw,0,0)
        renderer:endShadow()
        overlay.clip(math.floor(x-w/2), math.floor(y-h/2), math.ceil(w), math.ceil(h))
        renderer:studio(distance, target, 26, x, y-14, true, pitch)
        renderer:draw(mesh, 0,0,0, yaw,0,0)
        renderer:finish()
        Panel.label(font, label, x, y+h/2-18, 16, 0xfff9ee, w-20, "center")
        overlay.unclip()
    end
    assert(window.screenshot("build/custom-wheels-" .. name .. ".png"))
    window.finish()
end

-- Show the outer face, with the caliper in its place behind the arms.
local function wheel(g, rim, colour)
    Custom.wheel(g, rim, 0.325, 0, colour)
    if not rim.solid then Custom.caliper(g, 0.325, rim.bore, rim.caliper) end
    return 6.2, 0, 1.2, -0.059
end

sheet("felgen", #Custom.rims, 5, function(g, i, colour)
    return i .. "  " .. Custom.rims[i], wheel(g, Custom.rim(1, i), i > 1 and arg[3] and colour or nil)
end)

local models, kinds = require("games.linden.vehicles.catalog"), {}
for kind, spec in ipairs(models) do
    if not spec.cycle then kinds[#kinds+1] = kind end
end
sheet("serie", #kinds, 5, function(g, i)
    return models[kinds[i]].name, wheel(g, Custom.rim(kinds[i], 1))
end)

local spec = {
    stripeX = 0.25, stripeY = 0, stripeZ = 0, stripeLength = 1.6,
    roofY = 1, roofZ = 0, halfWidth = 0.94, halfLength = 2.08,
}

sheet("folien", #Custom.wraps, 2, function(g, i, colour)
    g:box(0,0,0, 0.5,0.192,1.7, i%2 == 1 and 0x465964 or 0xd7e3da)
    Custom.finish(g, spec, 0, i, 1, colour)
    return i .. "  " .. Custom.wraps[i], 5.85, 0, math.pi/2, 0
end)

sheet("dienste", 6, 2, function(g, i)
    local job = math.ceil(i/2)+1
    Custom.finish(g, spec, 0, 1, job, 0x219582)
    if i%2 == 1 then
        g:box(0,0,0, 0.5,0.43,1.76, 0xd7e3da)
        return Custom.services[job], 5.92, 0, -math.pi/2, 0
    end
    g:box(0,0.979,0, 1.28,0.042,1.57, 0x425763)
    if job == 2 then Custom.beacons(g, spec, 1) end
    local yaw = job == 4 and 0.67 or -0.24
    return Custom.services[job] .. " · Dach", job == 3 and 3.9 or 6.1, 1.08, yaw, job == 4 and -0.43 or -0.16
end)

assert(not window.visible())
print(("PASS custom wheels | %d rims, %d wraps, 3 service kits"):format(#Custom.rims, #Custom.wraps))
