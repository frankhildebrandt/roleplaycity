local iron, axle = 0x243138, 0x343e43
-- The ladder frame below the cab and the box, with its axles and springs.
return function(g, spec, level)
    local front, rear = -3.2, 3.3
    for side = -1, 1, 2 do g:box(side*0.36,0.82,(front+rear)/2, 0.08,0.2,rear-front,iron) end
    g:box(0,0.94,(front+rear)/2+0.3, 1.3,0.06,rear-front-0.7,iron)
    for _, z in ipairs({-spec.axle, spec.axle}) do
        g:tube(-0.7,spec.radius,z, 0.7,spec.radius,z, 0.055,0.055,level == 0 and 10 or 5,axle)
    end
    if level ~= 0 then return end
    g:oval(0,spec.radius,spec.axle, 0.17,0.16,0.18,10,axle)
    g:tube(0,spec.radius+0.06,spec.axle, 0,0.68,-1.3, 0.04,0.04,8,axle)
    for side = -1, 1, 2 do
        for _, z in ipairs({-spec.axle, spec.axle}) do
            g:box(side*0.56,spec.radius+0.085,z, 0.07,0.045,1.1,axle)
            g:tube(side*0.62,spec.radius+0.05,z+0.16, side*0.5,0.86,z+0.2, 0.028,0.028,8,axle)
        end
    end
    g:tube(0.62,0.42,-0.9, 0.62,0.42,1.2, 0.045,0.045,10,0x6f7679)
    g:tube(0.62,0.42,0.1, 0.62,0.42,0.9, 0.09,0.09,12,0x6f7679)
end
