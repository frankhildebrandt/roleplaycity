local sin, cos = math.sin, math.cos
local nape = {{50, 54, 52}, {51, 43, 55}}
local hair = {{57, 60, 59}, {58, 49, 62}}

-- Join the cheek fasteners above the ears, with a folded lining and a short adjuster at the nape.
return function(mesh, look, far, right, left, height, half, color, trim)
    local female, shaved = look.body == 2, look.hair == 9
    local width = (female and 78 or 80)+1.9*math.max(0, 5-look.shape)+(shaved and 0 or 7)
    if female and look.profile == 2 then width = width-2 end
    local rear = (shaved and nape or hair)[look.body][look.profile]
    local n, mid = far and 14 or 32, female and -46 or -54
    local top, low = {}, {}
    local function add(p)
        top[#top+1] = {p[1], p[2]+half, p[3]}
        low[#low+1] = {p[1], p[2]-half, p[3]}
    end
    add(right)
    for i = 0, n do
        local a = 1.99*(1-2*i/n)
        local x = (width+(female and 5 or 3)*sin(2*a)^2)*sin(a)
        add({x, height-4*cos(a), mid+(rear-mid)*cos(a)})
    end
    add(left)
    mesh:strip(low, top, color)
    mesh:strip(top, low, color)
    if far then return end
    for i = 2, #low do mesh:tube(low[i-1], low[i], 0.95, trim, nil, 4) end
    mesh:box(0, height-4, rear, 21, 2*half+3, 5, trim)
    mesh:box(0, height-4, rear+3, 11, 2*half-1, 2, color)
end
