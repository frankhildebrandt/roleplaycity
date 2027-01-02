local circle, line, rect = overlay.circle, overlay.line, overlay.rect
local arc, triangle = overlay.arc, overlay.triangle

local function stroke(x, y, bx, by, width, color)
    line(x, y, bx, by, width, color)
    circle(x, y, width / 2, color)
    circle(bx, by, width / 2, color)
end

local function wave(c, accent)
    rect(-7, -3, 15, 15, 7, c)
    stroke(-4, 6, -11, 0, 3.8, c)
    stroke(-5.3, 1, -8, -8, 3.3, c)
    stroke(-1.6, -1, -3.2, -11.8, 3.4, c)
    stroke(2.4, -1, 1.8, -11, 3.4, c)
    stroke(6.4, 2, 6.7, -7, 3.2, c)
    arc(3, -3, 10.8, 1.8, -33, 17, accent)
    arc(-3, 2, 11.6, 1.8, 109, 153, accent)
end

local function nod(c, accent, bg)
    circle(-5, -2, 7.6, c)
    rect(-10, -1, 7, 11, 2, c)
    rect(-5, 0, 7, 6, 2, c)
    triangle(1, -6, 5, 1, 0, 1, c)
    circle(-0.9, -2.4, 1.1, bg)
    arc(-2, -2, 14, 2.4, -44, 35, accent)
    triangle(5.5, 9.5, 7.3, 1.9, 13.8, 7.5, accent)
end

local function shake(c, accent, bg)
    rect(-6.5, -9.5, 13, 16, 6.5, c)
    rect(-3, 4, 6, 6, 2, c)
    for side = -1, 1, 2 do
        circle(2.6 * side, -2, 1.1, bg)
        local x = 9 * side
        triangle(x, -6, x + side * 5.5, -1.5, x, 3, accent)
    end
end

local function like(c, accent)
    rect(-13, 0, 5, 11, 1.4, accent)
    rect(-6, -1, 14, 12, 2, c)
    stroke(-3, 1, 2, -6.5, 5, c)
    stroke(2, -6, 2, -10.5, 5, c)
    for i = 0, 3 do rect(-4, -2.5 + 3.5 * i, 17 - i, 3.2, 1.6, c) end
end

local function point(c, accent)
    rect(-14, -4.5, 5, 11, 1.4, accent)
    rect(-7, -5.3, 11, 13, 3, c)
    stroke(-3, -4, 12, -4, 4.2, c)
    stroke(-5.3, -4, -2, -8, 3.8, c)
    for i = 0, 2 do rect(-4, -1.5 + 3.5 * i, 11 - i, 3.2, 1.6, c) end
end

local function bust(c)
    circle(0, -5, 5, c)
    rect(-5.5, 2, 11, 10, 3.5, c)
end

local function shrug(c, accent)
    bust(c)
    for side = -1, 1, 2 do
        stroke(side * 4, 4, side * 8, 8, 3.4, c)
        stroke(side * 8, 8, side * 12, 0, 3.4, c)
        stroke(side * 9.5, -2, side * 14, -2, 2.8, accent)
    end
end

local function bow(c, accent)
    stroke(-9, 11, -9, -1, 6, c)
    stroke(-9, -1, 1, 3, 6, c)
    circle(8.7, 5.8, 4.3, c)
    stroke(-1, 3, -1, 12, 3.2, c)
    arc(-4, 2, 14, 2.4, -108, -40, accent)
    triangle(9, -2, 1, -5, 7, -10, accent)
end

local function salute(c, accent)
    bust(c)
    stroke(-4, 4, -8, 11, 3.5, c)
    stroke(4, 4, 13, -2, 3.5, c)
    stroke(13, -2, 6.5, -8, 3.5, c)
    rect(-6, -12, 11, 4.5, 2, accent)
    stroke(-5, -7.7, 6.5, -7.7, 2.2, accent)
end

local function clap(c, accent, bg)
    stroke(5, 7.5, -1, -6.5, 7.8, accent)
    stroke(8, 5, 3, -6.7, 3.2, accent)
    stroke(8, 4.5, 9, -1, 3.3, accent)
    stroke(1, 8, -5.8, -5.8, 6.4, bg)
    stroke(1, 6, -5.8, -5.8, 3.2, c)
    stroke(-2, 7, -9.2, -3.2, 3.2, c)
    stroke(-4, 8, -11.5, 1.3, 3.1, c)
    stroke(-3.5, 8.4, -0.4, 6.5, 8, c)
    stroke(2.2, 7, 1.8, 1.2, 3.4, c)
    stroke(-12, -10, -10, -8.5, 2, accent)
    stroke(-6, -13.5, -5.5, -11, 2, accent)
    stroke(0, -13.8, -0.6, -11.9, 2, accent)
end

local function handsUp(c, accent)
    bust(c)
    for side = -1, 1, 2 do
        stroke(side * 4, 4, side * 10, 1, 3.6, c)
        stroke(side * 10, 1, side * 11, -6, 3.6, c)
        rect(side * 11 - 2.4, -13, 4.8, 6.6, 2.4, accent)
        stroke(side * 10, -8, side * 7.8, -10, 2, accent)
    end
end

local function shade(c, accent, bg)
    circle(-4, -1.8, 5.5, c)
    rect(-11, 5, 14, 8, 4, c)
    stroke(1, 8, 8, 3, 3.4, c)
    stroke(8, 3, 1, -5.5, 3.4, c)
    stroke(-8, -5.5, 3, -5.5, 5, bg)
    stroke(-8, -5.5, 3, -5.5, 2.6, c)
    circle(-1.6, -0.9, 0.9, bg)
    circle(10, -9, 2.5, accent)
    for i = 0, 5 do
        local a = i * math.pi / 3
        circle(10 + math.cos(a) * 5, -9 + math.sin(a) * 5, 0.95, accent)
    end
end

local function heart(c, accent)
    circle(-5.6, -3.5, 6.9, c)
    circle(5.6, -3.5, 6.9, c)
    triangle(-5.6, -3.5, 5.6, -3.5, 0, 9.5, c)
    triangle(-10.6, 1.2, 10.6, 1.2, 0, 12.1, c)
    arc(-5.5, -3.6, 4.5, 1.8, 181, 259, accent)
end

local function dance(c, accent)
    circle(2, -11, 3.1, c)
    stroke(1, -5, -2, 2, 5.3, c)
    stroke(1, -5, 8, -5, 2.8, c)
    stroke(8, -5, 11, -11, 2.8, c)
    stroke(0, -5, -6, -2, 2.8, c)
    stroke(-6, -2, -11, -6, 2.8, c)
    stroke(-2, 2, -7, 12, 3.4, c)
    stroke(-2, 2, 6, 5, 3.4, c)
    stroke(6, 5, 3, 11, 3.4, c)
    stroke(7, 10, 11, 10, 1.8, accent)
    stroke(9, 6, 13, 6, 1.8, accent)
end

-- Three footprints on their way, joined by the beat.
local function choreo(c, accent)
    stroke(-9, 9, -1, 1, 1.6, accent)
    stroke(-1, 1, 8, -7, 1.6, accent)
    for _, print in ipairs({{-9, 9}, {-1, 1}, {8, -7}}) do
        circle(print[1], print[2], 4.2, c)
        circle(print[1] + 3.2, print[2] - 3.6, 2.4, c)
    end
end

local function seat(c, accent)
    circle(-1, -10.5, 3.2, c)
    stroke(-3, -4, -4, 3.5, 5.3, c)
    stroke(-4, 4, 5, 3, 4, c)
    stroke(5, 3, 7, 11.5, 3.4, c)
    stroke(7, 11.5, 10, 11.5, 2.8, c)
    stroke(-1, -4, 4, -0.5, 2.8, c)
    stroke(-9.5, -6, -8.5, 8.5, 2.2, accent)
    stroke(-8.5, 8.5, 2, 8.5, 2.2, accent)
    stroke(-8, 9, -8, 13, 2.2, accent)
    stroke(1.5, 9, 1.5, 13, 2.2, accent)
end

return {wave, nod, shake, like, point, shrug, bow, salute, clap, handsUp, shade, heart, dance, choreo, seat}
