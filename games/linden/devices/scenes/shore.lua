local rect, circle, tri, line = overlay.rect, overlay.circle, overlay.triangle, overlay.line

local function sky(w, horizon)
    for i = 0, 79 do
        local t = i / 79
        local color = math.floor(27 + 221*t^1.36) * 65536 + math.floor(69 + 112*t) * 256 + math.floor(88 + 41*t)
        rect(0, 31 + (horizon - 31)*i/80, w, (horizon - 31)/80 + 1, 0, color)
    end
end

local function ridge(w, horizon, heights, color)
    local step = w / (#heights - 1)
    for i = 1, #heights-1 do
        local x = (i - 1) * step
        local a, b = horizon - heights[i], horizon - heights[i + 1]
        tri(x, a, x + step, b, x, horizon, color)
        tri(x + step, b, x + step, horizon, x, horizon, color)
    end
end

local function lake(w, horizon, sx)
    for i = 0, 69 do
        local t = (1 - i/69)^2
        local color = math.floor(18 + 92*t) * 65536 + math.floor(49 + 90*t)*256 + math.floor(62 + 79*t)
        rect(0, horizon + i*2, w, 2.2, 0, color)
    end
    for i = 1, 25 do
        local x = sx + math.sin(i*9.94) * (8 + 0.6*i)
        local width = 17 + 8*math.cos(3.43*i) + i*0.68
        local alpha = math.floor(160 * (1-i/27))
        rect(x-width, horizon + 3.2*i, 2*width, 1.6, 0, alpha * 16777216 + 0xffdaa1)
    end
    for i = 1, 31 do
        local x, y = 16 + (w-32)*(0.5 + 0.48*math.sin(5.43*i)), horizon + i*3
        rect(x-12, y, 24, 1.2, 0, 0x259ed0cc)
    end
end

local function forest(w, horizon, side)
    local x, sign = side*w, 1 - 2*side
    local depth = side == 0 and 30 or 9
    local count = math.ceil(w * (side == 0 and 0.043 or 0.023))
    local color = 0x173b48
    local edge = x + sign * (count+1)*8
    tri(x, horizon-depth, edge, horizon+17, x, horizon+17, color)
    tri(x, horizon+17, edge, horizon+17, x, horizon+26, 0x80244450)
    for i = 1, count do
        local cx = x + sign * i*8
        local t = i/(count+1)
        local y = horizon - depth + (17 + depth)*t + 3
        local h = (1 - t)* (30 + 24*math.sin(1.7*i)^2) + 5
        rect(cx-1, y-h, 2, h, 0, color)
        for j = 1, 3 do
            local r = math.min(8, h*(0.092+j*0.033))
            local base = y - h*(3-j)*0.23
            tri(cx, base-h*0.53, cx-r, base, cx+r, base, color)
        end
    end
end

local function boat(x, y)
    local sail, hull = 0xffedc4, 0x152f39
    line(x, y, x, y-38, 1.5, hull)
    tri(x-2, y-34, x-2, y-7, x-17, y-7, sail)
    tri(x+3, y-28, x+3, y-7, x+14, y-7, 0xf3b171)
    tri(x-21, y-4, x+22, y-4, x-14, y+1, hull)
    tri(x+22, y-4, x-14, y+1, x+14, y+1, hull)
    rect(x-12, y+4, 27, 1, 0, 0x9bf7d198)
end

-- Original shoreline illustration for both device backgrounds.
return function(ui)
    local w, h = ui.w, ui.h
    local horizon, sx = math.floor(h * 0.485), w * (ui.phone and 0.70 or 0.74)
    rect(0, 0, w, h, ui.phone and 31 or 15, 0x12313e)
    rect(0, 0, w, 90, ui.phone and 31 or 15, 0x1b4558)
    sky(w, horizon)
    overlay.glow(sx, horizon - 55, w * 0.62, math.min(187, horizon - 68), 0x72ffb57d)
    circle(sx, horizon - 56, ui.phone and 32 or 50, 0xffe6aa)
    for i = 1, 4 do
        local x, y = sx - 65 + i*11, horizon - 87 - 5*math.sin(1.7*i)
        line(x - 4, y - 2, x, y, 1.4, 0x38596b)
        line(x + 4, y - 2, x, y, 1.4, 0x38596b)
    end
    ridge(w, horizon, {56, 44, 58, 60, 83, 55, 64, 46, 33, 22, 38, 35, 54}, 0x846e73)
    ridge(w, horizon, {73, 78, 60, 52, 48, 30, 37, 22, 10, 7, 16, 24, 21}, 0x3d5965)
    lake(w, horizon, sx)
    forest(w, horizon, 0)
    forest(w, horizon, 1)
    boat(w*0.48, horizon+13)
end
