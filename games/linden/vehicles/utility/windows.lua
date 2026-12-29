local side = require("games.linden.vehicles.utility.panels").side
local Glass = require("games.linden.vehicles.glass")
local rubber, dark = 0x1b282f, 0x153e606e

-- Each pillar has separate feet and shoulders, given as X, Y, Z and depth along Z.
local function post(g, s, bottom, top, color, level)
    local x,y,z,d = unpack(bottom)
    local u,v,w,h = unpack(top)
    local a,b,c,e = {x,y,z}, {u,v,w}, {u,v,w+h}, {x,y,z+d}
    side(g, s, a,b,c,e, color)
    if level == 2 then return end
    local f,k,l,m = {x-0.049,y,z}, {u-0.049,v,w}, {u-0.049,v,w+h}, {x-0.049,y,z+d}
    side(g, s, f,k,b,a, color)
    side(g, s, e,c,l,m, color)
    side(g, s, m,l,k,f, rubber)
end

local function sill(g, s, start, finish, level)
    local x,y,z,d = unpack(start)
    local u,v,w = unpack(finish)
    local a, b = {x,y+0.034,z+d}, {u,v+0.034,w}
    side(g, s, {x,y,z+d}, a,b, {u,v,w}, rubber)
    side(g, s, a, {x-0.073,y+0.034,z+d}, {u-0.073,v+0.034,w}, b, rubber)
    if level > 0 then return end
    side(g, s, {u-0.073,v-0.024,w}, {u-0.073,v+0.034,w},
               {x-0.073,y+0.034,z+d}, {x-0.073,y-0.024,z+d}, rubber)
end

-- Hang one pane between each two pillars, one behind the first and one before the last.
local function glaze(g, pillars, color)
    local first, last = pillars[1], pillars[#pillars]
    for i = 2, #pillars do
        local foot, top = pillars[i-1][1], pillars[i-1][2]
        for s = -1, 1, 2 do
            Glass.side(g, s, {foot[1],foot[2],foot[3]+foot[4]}, {top[1],top[2],top[3]+top[4]},
                       pillars[i][2], pillars[i][1], color)
        end
    end
    local d, c = last[1], last[2]
    Glass.across(g, true, first[1], first[2], color)
    Glass.across(g, false, {d[1],d[2],d[3]+d[4]}, {c[1],c[2],c[3]+c[4]}, color)
end

return function(g, level, pillars)
    if level == 2 then
        for _, p in ipairs(pillars) do
            local x,y,z,d = unpack(p[2])
            p[2] = {x-0.04,y+0.016,z,d}
        end
    end
    for s = -1, 1, 2 do
        for i, p in ipairs(pillars) do
            post(g, s, p[1], p[2], p[3] or rubber, level)
            if level < 2 and i > 1 then sill(g, s, pillars[i-1][1], p[1], level) end
        end
    end
    glaze(g, pillars, level == 2 and dark or Glass.clear)
end
