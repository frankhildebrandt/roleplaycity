local label = require("games.linden.ui.panel").label
local ink, paper, soft = 0x11232a, 0xfff9ee, 0xb2c5c6
local first, sweep = 138, 264

local function mark(angle, inner, outer, width, color)
    local x, y = math.cos(math.rad(angle)), math.sin(math.rad(angle))
    overlay.line(x*inner, y*inner, x*outer, y*outer, width, color)
end

-- Each drivetrain uses its own shaft speed, including the crank on a bicycle.
local function scale(value, accent, combustion)
    local angle = first + sweep * value
    local limit = combustion and first + sweep * 0.9 or first + sweep
    overlay.arc(0, 0, 75, 6, first, first + sweep, 0x355158)
    if combustion then overlay.arc(0, 0, 75, 6, limit, first + sweep, 0x954645) end
    if angle > first then overlay.arc(0, 0, 75, 6, first, math.min(angle, limit), accent) end
    if angle > limit then overlay.arc(0, 0, 75, 6, limit, angle, 0xff8177) end
    for i = 0, 30 do
        local major = i % 5 == 0
        local a = first + sweep * i / 30
        mark(a, major and 59 or 62, 66, major and 2 or 1.3, a <= angle and paper or 0x799499)
    end
    mark(angle, 59, 79, 6, ink)
    mark(angle, 60, 78, 3, paper)
end

-- One arrow points to the side that the indicators announce, both together to the hazard lights.
local function arrow(side, lit)
    local color = lit and 0x6fe38f or 0x24424a
    overlay.triangle(side*48, 54, side*36, side*-8 + 54, side*36, side*8 + 54, color)
    overlay.rect(side < 0 and -37 or 28, 50.5, 9, 7, 0, color)
end

return function(font, car, spec, accent, x, lit)
    local rpm, gear = car.rpm or 0, car.gear or 0
    local speed = math.floor(math.abs(car.speed)*3.6 + 0.5)
    local drive = gear < 0 and "R" or gear == 0 and "N" or tostring(gear)
    overlay.push(x, -84, 1)
    overlay.circle(0, 3, 85, 0x40051018)
    overlay.circle(0, 0, 84, 0x628584)
    overlay.circle(0, 0, 82.5, ink)
    scale(math.min(1, rpm/spec.redline), accent, spec.kind == "petrol" or spec.kind == "diesel")
    label(font, ("%.0f U/min"):format(rpm), 0, -40, 15, soft, 78, "center")
    label(font, tostring(speed), 0, -8, 65, paper, 104, "center")
    label(font, "km/h", 0, 24, 18, soft, 60, "center")
    local badge = gear < 0 and 0xffcf8f or gear == 0 and soft or accent
    overlay.rect(-17, 40, 34, 29, 7, badge)
    label(font, drive, 0, 54, 25, ink, 30, "center")
    if car.spec.turn then
        local signal = lit and car.signal or 0
        arrow(-1, signal % 2 == 1)
        arrow(1, signal >= 2)
    end
    overlay.pop()
end
