local satin, black, gold, rubber = 0x3d8f989c, 0x1a2023, 0x3dc49a45, 0x0e1214
-- The engine behind the seats, which one sees through the rear window: two banks under covers in the colour of the
-- model, the air box with its runners between them, a brace and the golden shield in front of the exhaust.
return function(body)
    local g, s = body.g, body.shape.engine
    local y, z = s.floor, s.z
    g:box(0, y+0.05, z, 0.62, 0.1, 0.62, black)
    for side = -1, 1, 2 do
        g:box(side*0.2, y+0.12, z, 0.17, 0.08, 0.56, s.color)
        for i = -2, 2 do g:tube(side*0.2,y+0.155,z+i*0.11, side*0.2,y+0.168,z+i*0.11, 0.022,0.02,8,black) end
        for i = -2, 2 do g:tube(side*0.14,y+0.15,z+i*0.11+0.05, side*0.05,y+0.19,z+i*0.11+0.05, 0.02,0.02,8,satin) end
        g:tube(side*0.56,y+0.16,z-0.2, side*0.08,y+0.2,z+0.36, 0.014,0.014,8,satin)
        g:tube(side*0.42,y+0.02,z+0.4, side*0.42,y+0.13,z+0.4, 0.07,0.07,14,rubber)
    end
    g:oval(0, y+0.2, z, 0.085, 0.045, 0.29, 10, satin)
    g:box(0, y+0.06, z+0.43, 0.6, 0.012, 0.18, gold)
end
