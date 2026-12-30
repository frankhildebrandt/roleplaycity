local Fleet = require("games.linden.vehicles")
local Hud = require("games.linden.hud")
local Record = require("games.linden.economy.record")
local Menu = require("games.linden.vehicles.workshop.menu")

-- UI hit boxes use logical coordinates even on a high-density framebuffer.
local function resize(width, height)
    window.minimum(560,420)
    window.resize(width,height)
    window.begin()
    window.finish()
    local w,h = window.size()
    assert(w == width and h == height)
end
assert(os.ensureDirectory("build"))
window.open(1320, 800, "Lindenholm · Werkstatt", true)
resize(1320, 800)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1536, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()
local fleet = Fleet.new({height = function() return 0 end})
local function view(car, hud)
    car.driver = 1
    local v = {me = {state = {car = car.id}, id = 1}, world = {vehicles = fleet}, inbox = {}}
    hud:launch("garage", v)
    v.inbox.economy = {status = "ready", state = Record.new()}
    hud.preview:sync(v.inbox)
    return hud.preview, v
end

local function capture(shop, name)
    shop:render(renderer, 1)
    shop:draw()
    local l = shop.layout
    for _, r in ipairs(l.items) do
        assert(r.x >= 0 and r.y >= 0 and r.x+r.w <= l.w+0.001 and r.y+r.h <= l.h+0.001, name)
        assert(Menu.hit(shop, r.x+r.w/2, r.y+r.h/2) == r.action, name)
    end
    assert(window.screenshot("build/garage-" .. name .. ".png"))
    window.finish()
end

local function showroom(car)
    local hud = Hud.new(fonts, function(data) assert(data == "app econ view") end)
    local shop, v = view(car, hud)
    capture(shop, car.kind)
    shop:choose("paint", 24)
    shop:choose("accent", 55)
    if not car.spec.cycle then
        shop:choose("rim", (car.kind * 7) % 19 + 1)
        shop:choose("wrap", (car.kind * 5) % 15 + 1)
        shop:choose("trim", 58)
        shop:choose("service", car.kind % 4)
        shop.tab = 4
        if car.spec.roof then shop.stage.car.roof = 1 end
    end
    capture(shop, "trial-" .. car.kind)
    if car.kind == 2 then
        shop:choose("motor", 1)
        shop:choose("brakes", 2)
        shop:press("next", v.inbox)
        assert(shop.review and shop:price() > 0)
        capture(shop, "payment")
        shop:press("back", v.inbox)
        for key, value in pairs({chip=2, charger=4, exhaust=3, gearbox=2, gearing=1, nitro=3, tyres=2, strut=2, spoiler=5, kit=2, glow=7}) do
            shop:choose(key, value)
        end
        assert(shop.stage.car.fit.pulse == 1, "Choosing a colour switches the light on")
        for i = 1, #shop.tabs do
            shop.tab = i
            capture(shop, "menu-" .. i)
        end
        shop:press("next", v.inbox)
        capture(shop, "review")
        shop:press("back", v.inbox)
    end
    shop:press("back", v.inbox)
    assert(not hud.preview and not hud.device and car.code == "000000")
end

showroom(fleet.list[1])
for i = 11, 24 do showroom(fleet.list[i]) end
showroom(fleet.list[44])
resize(560,420)
showroom(fleet.list[16])
print("PASS workshop | 16 models, factory and live previews, palette, checkout and compact window")
