local Panels = require("games.linden.vehicles.convertibles.panels")
local profiles = require("games.linden.vehicles.convertibles.profiles")
local quad = Panels.quad
local rubber, liner = 0x222a30, 0x141b21

-- Each transverse section gives Z, half-width, shoulder, wing, inner edge and optional centre height.
local function section(row, model, level)
    local z, w, y, ridge, inner, middle = unpack(row)
    local edge = math.min(0.744, w-0.085)
    local side = {{w-0.045,model.floor,z}, {w,0.31,z}, {w,y,z}}
    local top = {side[3]}
    local n = level == 0 and 4 or 3
    local radius = (w-edge)*(model.sport and 0.47 or 0.65)
    for i = 1, n do
        local a = i*math.pi/(2*n)
        top[#top+1] = {w-radius*(1-math.cos(a)), y+(ridge-y)*math.sin(a), z}
    end
    if level == 0 then top[#top+1] = {(w-radius+edge)/2, ridge+(inner-ridge)*0.31, z} end
    top[#top+1] = {edge,inner,z}
    if middle then
        if level == 0 then top[#top+1] = {0.43, inner+(middle-inner)*0.73, z} end
        top[#top+1] = {0,middle,z}
    end
    return side, top
end

local function cap(g, side, top, color, front)
    local origin = {0,side[1][2],side[1][3]}
    local last = side[1]
    for _, line in ipairs({side, top}) do
        for i = 2, #line do
            local next = line[i]
            if front then Panels.triangle(g, origin, next, last, color)
            else Panels.triangle(g, origin, last, next, color) end
            last = next
        end
    end
end

-- The opening extends down to the sill. The lip follows the wing's changing width.
local function wheelArch(g, model, rows, i, paint, accent)
    local z, r = model.sections[i][1], model.spec.radius
    local first, final = rows.index[i-1], rows.index[i+1]
    local reach = r+0.09
    local function rib(w, j)
        local a = math.pi*(j-first)/(final-first)
        local u, v = -math.cos(a), math.sin(a)
        local lip = {w+0.013, r+(r+0.045)*v, z+(r+0.045)*u}
        return {{0.44,lip[2],lip[3]}, lip, {w,0.31+(r+reach-0.31)*v,z+reach*u}}
    end
    local function strip(a, b)
        quad(g, a[1], a[2], b[2], b[1], liner)
        quad(g, a[2], a[3], b[3], b[2], model.sport and paint or accent)
    end
    -- Double the resolution at the circular edge only. The shoulder stays on the coarser grid.
    local last
    for j = first, final do
        local depth, w, y = unpack(rows[j])
        local row = rib(w, j)
        row[4] = {w,y,depth}
        if last then
            local mid = rib((w+last[4][1])/2, j-0.5)
            strip(last, mid)
            strip(mid, row)
            Panels.triangle(g, last[3], last[4], mid[3], paint)
            Panels.triangle(g, last[4], row[4], mid[3], paint)
            Panels.triangle(g, mid[3], row[4], row[3], paint)
        end
        if j == first or j == final then
            local h, lip, edge = model.floor, row[2], row[3]
            local foot = {{0.44,h,lip[3]}, {w-0.032,h,lip[3]}, {w-0.045,h,edge[3]}}
            local a, b = foot, row
            if j == final then a, b = b, a end
            quad(g, a[1], a[2], b[2], b[1], rubber)
            quad(g, a[2], a[3], b[3], b[2], paint)
        end
        last = row
    end
end

local function skin(g, model, level, paint, accent)
    local rows = profiles(model, level)
    local lastSide, lastTop = section(rows[1], model, level)
    cap(g, lastSide, lastTop, paint, true)
    for i = 2, #model.sections do
        local wheel = model.sections[i].well or model.sections[i-1].well
        if model.sections[i].well then wheelArch(g, model, rows, i, paint, accent) end
        for j = rows.index[i-1]+1, rows.index[i] do
            local side, top = section(rows[j], model, level)
            if not wheel then Panels.join(g, lastSide, side, paint) end
            Panels.join(g, lastTop, top, paint)
            lastSide, lastTop = side, top
        end
    end
    cap(g, lastSide, lastTop, paint, false)
end

-- A folding roof needs a well behind the seats.
local function locker(g, model)
    if not model.wellStart then return end
    local a, b = model.wellStart, model.wellEnd
    local high, low, x = model.deck, model.deck-0.168, 0.744
    quad(g, {x,high,a}, {x,low,a}, {x,low,b}, {x,high,b}, liner)
    quad(g, {0,low,a}, {x,low,a}, {x,high,a}, {0,high,a}, liner)
    quad(g, {0,high,b}, {x,high,b}, {x,low,b}, {0,low,b}, liner)
end

return function(g, model, level, paint, accent)
    skin(g, model, level, paint, accent)
    locker(g, model)
    local s, h = model.spec, model.floor
    local length = 2*(s.axle-s.radius-0.09)
    g:box(0, h+0.014, 0, 0.88, 0.028, 2*s.halfLength-0.16, liner)
    g:box(0, h+0.018, 0, 2*s.stripeX-0.087, 0.038, length, rubber)
    for sign = -1, 1, 2 do
        local a, b = sign*s.axle-0.418, sign*s.axle+0.418
        quad(g, {0.44,h,a}, {0.44,0.72,a}, {0.44,0.72,b}, {0.44,h,b}, liner)
    end
end
