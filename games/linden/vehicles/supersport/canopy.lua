local Panels = require("games.linden.vehicles.convertibles.panels")
local Glass = require("games.linden.vehicles.glass")
local seal, lining, slat = 0x182329, 0x2a3338, 0x39464e

-- Height and half-width of the roof from the windscreen to the tail.
local crown = {
    {-0.215,1.297,0.676}, {-0.03,1.336,0.69}, {0.16,1.35,0.694}, {0.34,1.341,0.688}, {0.5,1.314,0.676},
    {0.78,1.235,0.655}, {1.08,1.127,0.638}, {1.38,1.018,0.628}, {1.64,0.94,0.622},
}
local post, last = 5, #crown
local base = 0.745

-- From the lower edge above the window over the shoulder to the centreline.
local function arch(row, level)
    local z, y, w = unpack(row)
    local profile = {{w,y-0.062,z}}
    local count = level == 0 and 4 or 2
    for i = 1, count do
        local a = i*math.pi/(2*count)
        profile[#profile+1] = {w-0.115*(1-math.cos(a)), y-0.062+0.054*math.sin(a), z}
    end
    profile[#profile+1] = {0.41,y-0.003,z}
    return profile
end

local function centre(row)
    return {{0.41,row[2]-0.003,row[1]}, {0,row[2],row[1]}}
end

local function roof(g, level, paint)
    local rows, middle = {}, {}
    for i, row in ipairs(crown) do rows[i], middle[i] = arch(row, level), centre(row) end
    for i = 2, last do
        Panels.join(g, rows[i-1], rows[i], paint)
        Panels.join(g, middle[i-1], middle[i], i <= post and paint or seal)
        if i <= post then
            local a, b = rows[i-1][1], rows[i][1]
            Panels.quad(g, {0,a[2]-0.012,a[3]}, a, b, {0,b[2]-0.012,b[3]}, lining)
        end
    end
    return rows
end

-- The flank behind the door falls from the roof onto the wing.
local function quarter(g, rows, model, paint)
    local function foot(row)
        local z = row[1][3]
        return {base, model.deck+0.008+0.02*math.min(1,(z-0.4)/0.9), z}
    end
    for i = post+1, last do
        Panels.quad(g, foot(rows[i-1]), rows[i-1][1], rows[i][1], foot(rows[i]), paint)
    end
    local top, low = rows[post][1], foot(rows[post])
    Panels.quad(g, {base-0.004,low[2]-0.012,0.36}, {top[1]+0.003,top[2]+0.012,0.355}, top, low, seal)
end

local function louvres(g)
    for i = post+1, last-1 do
        local a, b = crown[i-1], crown[i]
        for step = 0, 2 do
            local t = (step+0.35)/3
            local z, y = a[1]+(b[1]-a[1])*t, a[2]+(b[2]-a[2])*t
            Panels.quad(g, {0.375,y+0.004,z}, {0,y+0.007,z}, {0,y+0.013,z+0.05}, {0.375,y+0.01,z+0.05}, slat)
        end
    end
end

return function(g, model, level, paint, accent)
    local rows = roof(g, level, paint)
    quarter(g, rows, model, paint)
    local pane = level == 2 and 0x405963 or nil
    for sign = -1, 1, 2 do
        Glass.side(g, sign, {base,model.screenY+0.004,model.screenZ+0.07}, {0.678,1.238,-0.17},
            {0.679,1.262,0.36}, {base,0.885,0.36}, pane)
    end
    if level == 0 then louvres(g) end
end
