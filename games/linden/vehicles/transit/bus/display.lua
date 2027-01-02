local sign = require("games.linden.vehicles.transit.signs")
local amber, board = 0x01df9227, 0x0a1216
-- The boards with the number and the destination of the line. They hang behind the glass at the nose, beside the front
-- entrance and at the tail, and follow the bend of the wall.
local Display = {}

-- A place on the wall for lettering that reads to the right of whoever looks at it.
local function at(body, where, depth)
    local hull = body.hull
    return function(x, y)
        if where == "side" then return hull:at("wall", -x, y, depth) end
        local ahead = where == "front"
        if ahead then x = -x end
        local p = hull:at("wall", hull:across(ahead and -1 or 1, math.abs(x)), y, depth)
        return {x < 0 and -p[1] or p[1], p[2], p[3]}
    end
end

local function field(g, place, from, to, low, high, pieces)
    for i = 0, pieces-1 do
        local a, b = from + (to-from)*i/pieces, from + (to-from)*(i+1)/pieces
        local p, q, r, s = place(a, low), place(b, low), place(b, high), place(a, high)
        g:triangle(p[1],p[2],p[3], q[1],q[2],q[3], r[1],r[2],r[3], board)
        g:triangle(p[1],p[2],p[3], r[1],r[2],r[3], s[1],s[2],s[3], board)
    end
end

-- Text in the middle of a part of the board.
local function text(g, place, label, from, to, y, height)
    local middle = (from+to) / 2
    sign(g, label, 0, 0, 0, height, amber, function(u, v) return place(middle + u, y + v) end, to - from)
end

-- From afar the lettering lies on the plain sheets of the distant body.
function Display.build(g, body, level, display)
    local number, name = display and display.number or "7", display and display.name or "WESTHAFEN"
    local boards, depth = body.shape.boards, level == 2 and -0.03 or 0.03
    for where, b in pairs(boards) do
        if level < 2 or display or where == "front" then
            local from, to, low, high = unpack(b)
            if where == "side" then from, to = -to, -from end
            local back, face = at(body, where, depth), at(body, where, depth - 0.003)
            field(g, back, from, to, low, high, level == 2 and 2 or where == "front" and 12 or 1)
            local y, height = (low+high)/2, high - low - 0.07
            if where == "rear" then text(g, face, number, from + 0.04, to - 0.04, y, height)
            else
                text(g, face, number, from + 0.04, from + 0.34, y, height)
                text(g, face, name, from + 0.42, to - 0.05, y, 0.88*height)
            end
        end
    end
end

return Display
