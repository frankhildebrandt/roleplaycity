local quad = require("games.linden.vehicles.surfaces").quad

-- The destination board and the carrier's lettering share a five by seven stroke grid.
local letters = {
    ["7"] = {{0,6, 4,6, 1,0}},
    A = {{0,0, 0,4, 2,6, 4,4, 4,0}, {0,2, 4,2}},
    B = {{0,0, 0,6, 3,6, 4,5, 4,4, 3,3, 0,3}, {3,3, 4,2, 4,1, 3,0, 0,0}},
    D = {{0,0, 0,6, 2.8,6, 4,4.8, 4,1.2, 2.8,0, 0,0}},
    E = {{4,6, 0,6, 0,0, 4,0}, {0,3, 3,3}},
    F = {{4,6, 0,6, 0,0}, {0,3, 3,3}},
    G = {{4,6, 1,6, 0,5, 0,1, 1,0, 4,0, 4,3, 2.5,3}},
    H = {{0,6, 0,0}, {4,6, 4,0}, {0,3, 4,3}},
    N = {{0,0, 0,6, 4,0, 4,6}},
    O = {{1,6, 0,5, 0,1, 1,0, 3,0, 4,1, 4,5, 3,6, 1,6}},
    S = {{4,6, 0,6, 0,3, 4,3, 4,0, 0,0}},
    T = {{0,6, 4,6}, {2,6, 2,0}},
    U = {{0,6, 0,1, 1,0, 3,0, 4,1, 4,6}},
    W = {{0,6, 0,0, 2,2.4, 4,0, 4,6}},
}

-- Orient the lettering in the vehicle mesh, including on the opposite side of the box.
return function(g, text, x, y, z, height, ink, side)
    local step = height/7
    local function point(u, v)
        if side then return {x, y+(v-3)*step, z-side*u*step} end
        return {x+(z < 0 and -u or u)*step, y+(v-3)*step, z}
    end
    for i = 1, #text do
        local left = (i-1)*6 - (#text*3-1)
        for _, line in ipairs(letters[text:sub(i, i)]) do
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
