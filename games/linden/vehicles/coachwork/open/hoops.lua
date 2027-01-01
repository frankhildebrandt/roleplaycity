local steel, count, radius = 0x3d8f9a9d, 10, 0.016
-- Two roll bars behind the seats of a roadster. "hoops" has their place along the car and the height of their crown.
return function(body)
    local s, spec, g = body.shape, body.spec, body.g
    local z, high = unpack(s.hoops)
    local low, half = s.belt - 0.06, 0.15
    for side = -1, 1, 2 do
        local x, y = side*spec.seatX, low
        local u = x - half
        for i = 0, count do
            local a = math.pi*i/count
            local nextX, nextY = x - half*math.cos(a), high - 0.11 + 0.11*math.sin(a)
            g:tube(u,y,z, nextX,nextY,z, radius,radius,8,steel)
            u, y = nextX, nextY
        end
        g:tube(u,y,z, u,low,z, radius,radius,8,steel)
    end
end
