local Models = {}
local honey, oak, iron, ivory = 0xffcf8f, 0xcb8d5c, 0x8ac7bf, 0xfff9ee

-- Draw on a 40-unit square so the catalog stays legible at either window size.
local function brush(x, y, size)
    local s = size / 40
    local p = {}
    function p.rect(u, v, w, h, color)
        overlay.rect(x + u*s, y + v*s, w*s, h*s, s, color)
    end
    function p.line(u, v, a, b, weight, color)
        overlay.line(x + u*s, y + v*s, x + a*s, y + b*s, weight*s, color)
    end
    function p.tri(u, v, a, b, c, d, color)
        overlay.triangle(x + u*s, y + v*s, x + a*s, y + b*s, x + c*s, y + d*s, color)
    end
    return p
end

local function seat(p, bench)
    local inset = bench and 4 or 10
    local y = bench and 10 or 6
    for sign = -1, 1, 2 do
        local x = 20 + sign * (17 - inset)
        p.line(x, y, x + sign * 2, 33, 2.4, iron)
        if bench then
            p.rect(x - 2, 19, 5, 2, iron)
            p.rect(x - 1, 19, 2, 6, iron)
        end
    end
    p.rect(inset, y, 40 - inset * 2, 3.5, honey)
    p.rect(inset, y + 4.7, 40 - inset * 2, 3.4, honey)
    if not bench then p.rect(inset, y + 9.4, 40 - inset * 2, 3.4, honey) end
    p.rect(inset - 1, 23, 42 - inset * 2, 4, oak)
    p.rect(inset - 1, 22, 42 - inset * 2, 2.6, honey)
end

function Models.bank(p) seat(p, true) end
function Models.stuhl(p) seat(p, false) end

function Models.kiefer(p)
    p.line(19, 34, 20, 10, 3.1, oak)
    p.line(19, 29, 10, 19, 1.8, honey)
    p.line(20, 23, 30, 18, 1.8, oak)
    p.tri(4, 24, 11, 12, 21, 22, 0x5ca78a)
    p.tri(14, 21, 25, 10, 36, 23, 0x6ab18e)
    p.tri(8, 17, 16, 8, 23, 15, 0x93d9aa)
    p.tri(13, 12, 21, 4, 30, 15, 0xb3e7ae)
end

function Models.seehaus(p)
    p.rect(8, 17, 24, 14, ivory)
    p.rect(26, 7, 4, 9, oak)
    p.tri(8, 18, 20, 8, 32, 18, ivory)
    p.line(5, 19, 21, 6, 3.6, 0xe9936f)
    p.line(19, 6, 35, 19, 3.6, 0xe9936f)
    p.rect(18, 21, 5, 10, 0x2d6e68)
    for i = 11, 25, 14 do p.rect(i, 21, 4, 5, 0x455f6d) end
    p.rect(6, 31, 28, 2, iron)
end

local function cube(p)
    p.tri(5, 13, 20, 5, 35, 13, ivory)
    p.tri(5, 13, 20, 21, 35, 13, ivory)
    p.tri(5, 13, 20, 21, 5, 28, iron)
    p.tri(5, 28, 20, 21, 20, 36, iron)
    p.tri(35, 13, 20, 21, 35, 28, 0x588f8f)
    p.tri(35, 28, 20, 21, 20, 36, 0x588f8f)
end

return function(id, x, y, size)
    local draw = Models[id] or cube
    draw(brush(x, y, size))
end
