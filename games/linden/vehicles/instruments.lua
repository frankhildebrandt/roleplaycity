local Power = require("games.linden.vehicles.power")
local Boost = require("games.linden.vehicles.instruments.boost")
local dial = require("games.linden.vehicles.instruments.dial")
local icons = require("games.linden.vehicles.instruments.icons")
local label = require("games.linden.ui.panel").label
local Gamepad = require("games.linden.gamepad")
local paper, mint, amber, red = 0xfff9ee, 0x91e2c6, 0xffcf8f, 0xff8177
local names = {petrol = "Benzin", diesel = "Diesel", electric = "Elektro"}
local reserve, critical, damaged = 0.15, 0.05, 0.25
local wide = {top = -138, width = 266, height = 101, dialX = -266}
local narrow = {top = -264, width = 184, height = 126, dialX = -92}

-- Reserve zero for an empty tank or a vehicle that can no longer move.
local function percent(value)
    if value <= 0 then return "0 %" end
    if value < 0.01 then return "<1 %" end
    return math.floor(value*100 + 0.5) .. " %"
end

local function warning(energy, health, electric)
    local fuel
    if energy == 0 then fuel = electric and "Akku leer" or "Tank leer"
    elseif energy and energy <= reserve then fuel = electric and "Akku schwach" or "Tankreserve" end
    if health > damaged then return fuel end
    if fuel then return (health == 0 and "Panne" or "Schaden") .. " · " .. fuel end
    return health == 0 and "Panne" or "Stark beschädigt"
end

local horns = {"Blaulicht an", "Martinshorn dazu", "Blaulicht aus"}   -- what the key does next

local function row(font, y, icon, name, value, color)
    overlay.push(11, y, 1)
    icon(color)
    overlay.pop()
    label(font, name, 29, y, 18, paper, 65)
    label(font, percent(value), 157, y, 21, color, 54, "right")
end

local function gauge(fonts, car, kind, energy, health, accent)
    if energy then
        local color = energy <= critical and red or energy <= reserve and amber or accent
        row(fonts.bold, 24, kind == "electric" and icons.battery or icons.pump, names[kind], energy, color)
        for i = 0, 9 do
            local x, fill = i*16, energy*10 - i
            overlay.rect(x, 42, 13, 9, 1.5, 0x3f5960)
            if fill > 0 then overlay.rect(x, 42, math.max(2, math.min(1, fill)*13), 9, 1.5, color) end
        end
    else
        label(fonts.serif, car.spec.name, 0, 23, 20, paper, 157)
        label(fonts.bold, "Fahrrad", 0, 45, 17, accent, 157)
    end
    local condition = health == 0 and red or health <= damaged and amber or paper
    row(fonts.bold, 76, icons.wrench, "Zustand", health, condition)
end

local function housing(y, w, h)
    overlay.rect(-w, y+3, w+2, h+2, 20, 0x40051018)
    overlay.rect(-w, y, w, h, 19, 0x628584)
    overlay.rect(-w+1.5, y+1.5, w-3, h-3, 18, 0x11232a)
end

local function banner(font, top, text, color, icon)
    local width = math.min(350, font:width(text, 18, 0) + (icon and 58 or 32))
    if width > narrow.width then top = math.min(top, -168) end
    local y = top - 22
    overlay.rect(-width, y-16, width, 32, 10, 0xf811232a)
    if icon then
        overlay.push(21-width, y, 1)
        icon(color)
        overlay.pop()
    end
    label(font, text, -16, y, 18, color, width - (icon and 50 or 32), "right")
    return y-16
end

-- Leave room for the chase camera's vehicle and follow the phone as it slides in.
local function position(peek, inbox)
    local w, h = window.size()
    local scale = math.min(1.25, math.max(0.8, math.min(w/1120, h/760)))
    local layout = w/2 - h*0.2 < 380*scale and narrow or wide
    local bottom = h - 28*scale
    if peek then bottom = math.min(bottom, peek.y - 15) end
    if inbox and inbox.warning then bottom = math.min(bottom, h-96) end
    return w - 28*scale, bottom, scale, layout
end

return function(view, fonts, peek)
    local car = view.world.vehicles.list[view.me.state.car]
    if not car or car.driver ~= view.me.id then return end
    local spec = Power.spec(car)
    local electric = spec.kind == "electric"
    local accent = electric and 0x83dcff or mint
    local energy = spec.kind ~= "pedal" and (car.energy or 1)
    local health = math.max(0, 1 - (car.damage or 0))
    local x, y, scale, layout = position(peek, view.inbox)
    overlay.push(x, y, scale)
    local top = layout.top
    housing(top, layout.width, layout.height)
    overlay.push(-171, top, 1)
    gauge(fonts, car, spec.kind, energy, health, accent)
    overlay.pop()
    dial(fonts.bold, car, spec, accent, layout.dialX, view.world.vehicles.lit)
    top = Boost.draw(fonts.bold, car, top)
    local alert = warning(energy, health, electric)
    if alert then
        local urgent = health == 0 or energy and energy <= critical
        top = banner(fonts.bold, top, alert, urgent and red or amber, icons.warning)
    end
    local service = view.vehicleService
    if service == true then service = "Service verfügbar" end
    if service and service ~= "" then top = banner(fonts.bold, top, service, mint) end
    if car.spec.emergency then
        banner(fonts.bold, top, (Gamepad.used() and "Kreuz rechts" or "N") .. "   ·   " .. horns[(car.horn or 0) + 1], mint)
    end
    overlay.pop()
end
