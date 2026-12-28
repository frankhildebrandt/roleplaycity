local Tiles = {}

function Tiles.checks(p, colour, ink)
    p:base(colour)
    local n = math.min(32, math.ceil(p.width/0.06))
    for i = 0, n-1 do
        local y = i%2*0.5
        p:bar(ink, i/n,y,(i+1)/n,y+0.5)
    end
end

function Tiles.chevrons(p, colour, ink, tint)
    p:base(colour)
    local n = math.min(20, math.ceil(p.width/0.091))
    for i = 0, n-1 do
        p:bar(ink, i/n,0,(i+0.46)/n,0.5,0.52/n)
        p:bar(tint, (i+0.52)/n,0.5,(i+0.98)/n,1,-0.52/n)
    end
end

function Tiles.ice(p, colour, ink, tint)
    local n = math.min(12, math.ceil(p.width/0.182))
    for i = 0, n-1 do
        local l, m, r = i/n, (i+0.22+0.14*(i*3%5))/n, (i+1)/n
        p:patch(i%2 == 0 and ink or tint, l,0, m,1, l,1)
        p:patch(colour, l,0, r,0, m,1)
        p:patch(i%2 == 0 and tint or ink, m,1, r,0, r,1)
    end
end

function Tiles.honeycomb(p, colour, ink, tint)
    p:base(ink)
    local n = math.min(18, math.ceil(p.width/0.119))
    for i = 0, n-1 do
        local l, r = (i+0.05)/n, (i+0.95)/n
        local a, b = (i+0.28)/n, (i+0.72)/n
        local cell = i%3 == 1 and tint or colour
        p:patch(cell, l,0.5, a,0.095, b,0.095, r,0.5)
        p:patch(cell, l,0.5, r,0.5, b,0.905, a,0.905)
    end
end

-- Each weft crosses two warp threads. Move the crossing one cell on each row.
function Tiles.twill(p, colour, ink, tint)
    p:base(tint)
    local n = 4*math.min(8, math.ceil(p.width/0.17))
    for i = 0, n-1 do
        local l, r, y = (i+0.08)/n, (i+0.92)/n, i%4/4
        p:bar(ink, l,y,r,math.min(1,y+0.485))
        if y == 0.75 then p:bar(ink, l,0,r,0.235) end
        local v = (i+3)%4/4
        p:bar(colour, i/n,v+0.022,math.min(1,(i+1.95)/n),v+0.228)
        if i == n-1 then p:bar(colour, 0,v+0.022,0.95/n,v+0.228) end
    end
end

function Tiles.stars(p, colour, ink, tint)
    p:base(colour)
    local n = math.min(12, math.ceil(p.width/0.147))
    for i = 0, n-1 do
        local x, w = (i+0.5)/n, (i%2 == 0 and 0.39 or 0.19)/n
        local y, h = 0.45+i%2*0.18, i%2 == 0 and 0.44 or 0.205
        p:patch(ink, x,y, x-w,y, x-w/4,y-h/4, x,y-h)
        p:patch(tint, x,y, x,y-h, x+w/4,y-h/4, x+w,y)
        p:patch(ink, x,y, x+w,y, x+w/4,y+h/4, x,y+h)
        p:patch(tint, x,y, x,y+h, x-w/4,y+h/4, x-w,y)
    end
end

function Tiles.cubes(p, colour, ink, tint)
    local n = math.min(18, math.ceil(p.width/0.11))
    for i = 0, n-1 do
        local l, m, r = i/n, (i+0.5)/n, (i+1)/n
        p:patch(colour, l,0.25, m,0, m,0.5, l,0.75)
        p:patch(ink, m,0, r,0.25, r,0.75, m,0.5)
        p:patch(tint, l,0.75, m,0.5, r,0.75, m,1)
    end
end

function Tiles.leaves(p, colour, ink, tint)
    p:bar(ink, 0,0.46,1,0.54)
    local n = math.min(17, math.ceil(p.width/0.12))
    for i = 0, n-1 do
        local l, m, r = i/n, (i+0.46)/n, (i+0.91)/n
        p:patch(colour, l,0.54, m,0.58, r,1, m,0.94)
        p:patch(tint, l,0.46, m,0.065, r,0, m,0.42)
    end
end

return Tiles
