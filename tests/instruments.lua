package.path = "./?.lua;./?/init.lua;" .. package.path

local draw = require("games.linden.vehicles.instruments")
local Power = require("games.linden.vehicles.power")
local models = require("games.linden.vehicles.catalog")
local graphics, display = overlay, window
local w, h, bottom, labels, arcs, percentages
local transform, stack = {x = 0, y = 0, scale = 1}, {}
local car = {driver = 1, energy = 0.73, damage = 0.03}
local view = {me = {id = 1, state = {car = 1}}, world = {vehicles = {list = {car}}}, inbox = {}}
local font = {}
local fonts = {bold = font, serif = font}

-- Check logical coordinates, including the phone's frame and the gameplay notice.
local function bounds(x, y, width, height)
    local s = transform.scale
    local left, top = transform.x + x*s, transform.y + y*s
    assert(left > 0 and left + width*s < w and top > 0 and top + height*s < bottom)
end

local function noop() end
window = {size = function() return w, h end}
overlay = {rect = bounds, line = noop, triangle = noop}
function overlay.push(x, y, scale)
    local t = transform
    stack[#stack+1] = t
    transform = {x = t.x + x*t.scale, y = t.y + y*t.scale, scale = t.scale*scale}
end
function overlay.pop() transform = assert(table.remove(stack)) end
function overlay.circle(x, y, r) bounds(x-r, y-r, 2*r, 2*r) end
function overlay.arc(_, _, r, _, first, last)
    if r > 40 then arcs[#arcs+1] = last - first end
end
function font:width(text, size) return #text*size*0.52 end
function font:draw(text, x, y, size, color)
    bounds(x, y, self:width(text, size), size)
    labels[text] = color
    if text:sub(-1) == "%" then percentages = percentages + 1 end
end

local function render(peek)
    labels, arcs, percentages = {}, {}, 0
    bottom = peek and peek.y - 7 or view.inbox.warning and h - 88 or h
    draw(view, fonts, peek)
    assert(#stack == 0)
    return labels
end

local names = {petrol = "Benzin", diesel = "Diesel", electric = "Elektro", pedal = "Fahrrad"}
for _, size in ipairs({{560, 420}, {800, 600}, {1280, 800}, {1920, 1080}}) do
    w, h = unpack(size)
    for kind, model in ipairs(models) do
        car.kind, car.spec = kind, model
        local spec = Power.spec(car)
        car.rpm, car.gear, car.speed = spec.redline / 2, math.min(3, spec.gears), math.min(16.4, model.limit or 16.4)
        render()
        assert(labels["km/h"] and labels[tostring(car.gear)] and labels["97 %"])
        if car.speed == 16.4 then assert(labels["59"]) end
        assert(labels[names[spec.kind]] and labels[("%.0f U/min"):format(car.rpm)])
        assert(math.abs(arcs[#arcs]/arcs[1] - 0.5) < 1e-6)
        assert(not labels.NOS and not labels.Ladedruck)
        if not model.cycle and spec.kind ~= "electric" then
            car.fit, car.code, car.setup = {nitro = 1, charger = 2}, "getunt", nil
            assert(render().NOS and labels.Ladedruck and labels["97 %"])
            car.fit, car.code, car.setup = nil, nil, nil
            render()
        end
        if spec.kind == "pedal" then assert(percentages == 1 and not labels["73 %"])
        else assert(percentages == 2 and labels["73 %"]) end
    end
end

w, h = 560, 420
car.kind, car.spec, car.speed, car.gear, car.rpm = 4, models[4], -4.3, -1, 1330
car.energy = 0.16
assert(render().R and labels["15"] and not labels.Tankreserve and not labels["Service verfügbar"])
car.energy, view.vehicleService = 0.15, true
assert(render().Tankreserve and labels["Service verfügbar"])
local reserve = labels.Tankreserve
car.energy, view.vehicleService = 0.05, false
assert(render().Tankreserve and labels.Tankreserve ~= reserve and not labels["Service verfügbar"])
car.energy, car.damage = 0.001, 0.999
assert(render()["<1 %"] and not labels["0 %"] and labels["Schaden · Tankreserve"])
car.energy, car.damage = 1, 0.75
assert(render()["Stark beschädigt"] and labels["25 %"])
car.speed, car.gear, car.rpm, car.energy, car.damage = 0, 0, 0, 0, 0
assert(render().N and labels["Tank leer"] and labels["0 %"] and labels["100 %"])
car.kind, car.spec, car.energy = 3, models[3], 0.10
assert(render()["Akku schwach"])
car.energy, car.damage, view.vehicleService = 0, 1, "E   Pannenhilfe"
assert(render({y = h-103})["Panne · Akku leer"] and labels[view.vehicleService])
view.inbox.warning, view.vehicleService = {}, nil
assert(render()["Panne · Akku leer"] and not labels["E   Pannenhilfe"])
car.kind, car.spec = 12, models[12]
assert(render().Panne and percentages == 1 and labels.Fahrrad)
car.driver = 2
assert(not next(render()))
view.me.state.car = nil
assert(not next(render()))
overlay, window = graphics, display
print("PASS instruments | drivetrain scales, driver, warnings, service and viewport bounds")
