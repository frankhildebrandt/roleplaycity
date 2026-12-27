-- Keep both wrists still and lift the arms clear of the flanks during the fitting.
return function(pose, region)
    for _, sign in ipairs({-1, 1}) do
        local side = sign == -1 and "_l" or "_r"
        local inner = region == 27 or region == 28 or region == 31 or region == 32
        pose:rotate("clavicle" .. side, 0, 0, 0)
        pose:rotate("upperarm" .. side, -0.07, 0.06*sign, sign * (inner and 0.48 or -0.16))
        pose:rotate("lowerarm" .. side, -0.14, 0.03*sign, 0)
        pose:rotate("hand" .. side, 0, 0.16*sign, 0)
    end
end
