-- Match the scaled shell to the unscaled chin. A tied cap sits closer than a buckled helmet.
return function(mesh, look, far, tie, color)
    local level = (look.chinHeight or 4)-4
    local depth = (look.body == 1 and 127 or 111)+math.max(1.3*level, 2.8*level)
    local low = -depth/(1000*mesh.sy)
    for sign = -1, 1, 2 do
        local function at(x, y, z) return {sign*x, y, z} end
        local fork = at(78, -57, -29)
        local edges = {fork, at(65, low*0.71, -48), at(48, low*0.88, -67),
                       at(25, low*0.98, -78), at(0, low, -81)}
        if tie then
            table.insert(edges, 1, at(87, -32, 0))
            for i = 2, #edges do mesh:tube(edges[i-1], edges[i], 2.7, color) end
            mesh:tube(edges[#edges], at(19, low-6, -87), 3.2, color, 1.6)
            mesh:tube(at(19, low-6, -87), at(8, low-10, -85), 1.6, color)
        else
            local function tape(points, width)
                local left, right = {}, {}
                for i, p in ipairs(points) do
                    left[i], right[i] = {p[1], p[2], p[3]-width}, {p[1], p[2], p[3]+width}
                    if not far and i > 1 then
                        mesh:tube(left[i-1], left[i], 1.4, color, nil, 4)
                        mesh:tube(right[i-1], right[i], 1.4, color, nil, 4)
                    end
                end
                mesh:strip(left, right, color)
                mesh:strip(right, left, color)
            end
            tape({at(96, 29, 45), at(91, -24, 28), fork}, 6)
            table.insert(edges, 1, at(89, -17, -45))
            table.insert(edges, 1, at(96, 40, -48))
            tape(edges, 7)
            mesh:oval(fork[1], fork[2], fork[3], 4, 10, 12, 0x11151e, far and 6 or 10)
            if not far then mesh:tube(at(79, -57, -29), at(83, -57, -29), 4, 0xd8fc52) end
        end
    end
    if tie then mesh:oval(0, low, -82, 6, 5, 6, color) end
end
