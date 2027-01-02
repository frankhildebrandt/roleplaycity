local quad = require("games.linden.vehicles.surfaces").quad

-- The destination board and the carrier's lettering share a five by seven stroke grid.
local letters = {
    [" "] = {},
    ["."] = {{1.9,0, 2.1,0}},
    ["-"] = {{0.5,3, 3.5,3}},
    ["?"] = {{0,5, 1,6, 3,6, 4,5, 4,4, 2,3, 2,2}, {1.9,0, 2.1,0}},
    ["0"] = {{1,6, 0,5, 0,1, 1,0, 3,0, 4,1, 4,5, 3,6, 1,6}},
    ["1"] = {{0,4, 2,6, 2,0}, {0,0, 4,0}},
    ["2"] = {{0,6, 4,6, 4,3, 0,3, 0,0, 4,0}},
    ["3"] = {{0,6, 4,6, 4,0, 0,0}, {1,3, 4,3}},
    ["4"] = {{0,6, 0,2.5, 4,2.5}, {3,6, 3,0}},
    ["5"] = {{4,6, 0,6, 0,3, 4,3, 4,0, 0,0}},
    ["6"] = {{4,6, 0,6, 0,0, 4,0, 4,3, 0,3}},
    ["7"] = {{0,6, 4,6, 1,0}},
    ["8"] = {{0,0, 0,6, 4,6, 4,0, 0,0}, {0,3, 4,3}},
    ["9"] = {{0,0, 4,0, 4,6, 0,6, 0,3, 4,3}},
    A = {{0,0, 0,4, 2,6, 4,4, 4,0}, {0,2, 4,2}},
    B = {{0,0, 0,6, 3,6, 4,5, 4,4, 3,3, 0,3}, {3,3, 4,2, 4,1, 3,0, 0,0}},
    C = {{4,6, 1,6, 0,5, 0,1, 1,0, 4,0}},
    D = {{0,0, 0,6, 2.8,6, 4,4.8, 4,1.2, 2.8,0, 0,0}},
    E = {{4,6, 0,6, 0,0, 4,0}, {0,3, 3,3}},
    F = {{4,6, 0,6, 0,0}, {0,3, 3,3}},
    G = {{4,6, 1,6, 0,5, 0,1, 1,0, 4,0, 4,3, 2.5,3}},
    H = {{0,6, 0,0}, {4,6, 4,0}, {0,3, 4,3}},
    I = {{0.5,6, 3.5,6}, {2,6, 2,0}, {0.5,0, 3.5,0}},
    J = {{1,6, 4,6, 4,1, 3,0, 1,0, 0,1}},
    K = {{0,6, 0,0}, {4,6, 0,2.5}, {1.4,3.7, 4,0}},
    L = {{0,6, 0,0, 4,0}},
    M = {{0,0, 0,6, 2,3.5, 4,6, 4,0}},
    N = {{0,0, 0,6, 4,0, 4,6}},
    O = {{1,6, 0,5, 0,1, 1,0, 3,0, 4,1, 4,5, 3,6, 1,6}},
    P = {{0,0, 0,6, 3,6, 4,5, 4,4, 3,3, 0,3}},
    Q = {{1,6, 0,5, 0,1, 1,0, 3,0, 4,1, 4,5, 3,6, 1,6}, {2,2, 4,0}},
    R = {{0,0, 0,6, 3,6, 4,5, 4,4, 3,3, 0,3}, {1.6,3, 4,0}},
    S = {{4,6, 0,6, 0,3, 4,3, 4,0, 0,0}},
    T = {{0,6, 4,6}, {2,6, 2,0}},
    U = {{0,6, 0,1, 1,0, 3,0, 4,1, 4,6}},
    V = {{0,6, 2,0, 4,6}},
    W = {{0,6, 0,0, 2,2.4, 4,0, 4,6}},
    X = {{0,6, 4,0}, {4,6, 0,0}},
    Y = {{0,6, 2,3, 4,6}, {2,3, 2,0}},
    Z = {{0,6, 4,6, 0,0, 4,0}},
}

-- Orient the lettering in the vehicle mesh, including on the opposite side of the box. Instead of a side, a function may
-- carry the way to the right and upwards over to a curved surface.
return function(g, text, x, y, z, height, ink, side, width)
    text = tostring(text):upper():gsub("[\128-\191]", "")
    if text == "" then return end
    local step = height/7
    local advance = width and math.min(step,width/(6*#text-1)) or step
    local function point(u, v)
        if type(side) == "function" then return side(u*advance, (v-3)*step) end
        if side then return {x, y+(v-3)*step, z-side*u*advance} end
        return {x+(z < 0 and -u or u)*advance, y+(v-3)*step, z}
    end
    for i = 1, #text do
        local left = (i-1)*6 - (#text*3-1)
        for _, line in ipairs(letters[text:sub(i, i)] or letters["?"]) do
            for j = 1, #line-2, 2 do
                local a, b = left+line[j], line[j+1]
                local c, d = left+line[j+2], line[j+3]
                local dx, dy = c-a, d-b
                local scale = 0.5/math.sqrt(dx*dx+dy*dy)
                local u, v = dx*scale, dy*scale
                local tip = dx*dy == 0 and 1 or 0.41
                a, b, c, d = a-u*tip, b-v*tip, c+u*tip, d+v*tip
                quad(g, point(a+v,b-u), point(c+v,d-u), point(c-v,d+u), point(a-v,b+u), ink)
            end
        end
    end
end
