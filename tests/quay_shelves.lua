if not ... then package.path = "./?/init.lua;" .. package.path end

local district = require("games.linden.districts")
local stock = require("games.linden.scenery.shop_stock")
local wear = require("games.linden.scenery.shop_wear")
local abs, min, max = math.abs, math.min, math.max
local rear, epsilon = -10.175, 1e-6

-- The two side panels reach the backing. Their four corners give the full projection of a tilted volume.
local function shelf(title, row)
    local base = 0.6 + row*0.56
    local g, books, left = {}, {}
    local leaning, feet, faces = 0, 0, 0
    function g:triangle(x,y,z, u,v,w, a,b,c)
        faces = faces+1
        local lo, hi = min(x,u,a), max(x,u,a)
        local bay = math.floor((lo+hi)/2 / 2.06)
        assert(bay >= -2 and bay < 2)
        assert(lo >= bay*2.06 + 0.045 - epsilon and hi <= (bay+1)*2.06 - 0.045 + epsilon, "Stock inside upright")
        assert(min(z,w,c) >= rear - epsilon and max(z,w,c) <= -9.855 + epsilon, "Stock outside shelf depth")
        assert(min(y,v,b) >= base - epsilon and max(y,v,b) <= base + 0.48, "Stock crosses shelf board")
        if title == "Rösterei" then
            if y == base and v == base then feet = feet+1 end
        elseif x == u and y == v and w == c and min(z,w) == rear and b > v + 0.2 then
            if z == rear then
                left = {x = lo, low = y, bay = bay}
            else
                assert(abs(min(left.low,y) - base) < epsilon, "Floating book")
                if abs(a-x) > epsilon then leaning = leaning+1 end
                left.right = hi
                books[#books+1] = left
                left = nil
            end
        end
    end
    stock(g, 0, base, title, row)
    if title == "Rösterei" then
        assert(feet > 0 and feet%8 == 0, "Incomplete jar rim")
        return feet/8, 0, faces
    end
    table.sort(books, function(a,b) return a.x < b.x end)
    local gap = false
    for i = 2, #books do
        local a, b = books[i-1], books[i]
        assert(a.right <= b.x + epsilon, "Overlapping books")
        if a.bay == b.bay and b.x - a.right > 0.08 then gap = true end
    end
    assert(not left and gap, "Missing space for a removed volume")
    return #books, leaning, faces
end

-- Measure the offset from the solid face, including the sill, wrapping edge and shelf fronts.
local function clearance(x,y,z)
    if z > 0 then
        if y >= 0.55 then return z-0.22 end
        if abs(abs(x)-1.21) <= 0.28 then return z-0.295 end
        assert(abs(x) >= 1.49 and abs(x) <= 5.91)
        return z-0.17
    end
    if y < 0.1 then return y-0.005 end
    if z < -9 then
        if z > -9.855 then return z+9.855 end
        return y-(y < 1.5 and 1.16 or 1.72)
    end
    assert(abs(x-1.5) <= 3.222 and abs(z+7.65) <= 0.58)
    return max(y-1.13, z+7.075)
end

local function surfaces(title)
    local g, n = {}, 0
    function g:triangle(x,y,z, u,v,w, a,b,c)
        local dy = (w-z)*(a-x) - (u-x)*(c-z)
        local dz = (u-x)*(b-y) - (v-y)*(a-x)
        assert(dy >= 0 and dz >= 0 and dy+dz > 0, "Inward facing mark")
        local p,q,r = clearance(x,y,z), clearance(u,v,w), clearance(a,b,c)
        assert(min(p,q,r) > 0 and max(p,q,r) <= 0.008 + epsilon, title)
        n = n+1
    end
    wear(g, {x=0, title=title})
    assert(n > 0, title)
    return n
end

-- The 44-face bevel replaces a 12-face box. Pay for it and the marks from the former stock.
for i = -1, 0 do
    for _, shop in ipairs(district(i, 0)) do
        if not shop.fitted then
            local title, count, leaning = shop[1], 0, 0
            local faces = surfaces(title) + 44 - 12
            for row = 1, 4 do
                local n, tilted, cost = shelf(title, row)
                count, leaning, faces = count+n, leaning+tilted, faces+cost
            end
            assert(count < 144 and (title == "Rösterei" or leaning > 0), title)
            local budget = title == "Rösterei" and 48*44 or 144*12
            assert(faces <= budget, title)
            print(("%s: %d bodies, %d leaning, %d triangles saved"):format(title, count, leaning, budget-faces))
        end
    end
end
