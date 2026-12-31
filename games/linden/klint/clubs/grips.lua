-- Hands that really touch a level surface, one for each rig and measured on its skinned mesh. "shape" follows Hands,
-- "tilt" dips the fingers below the back of the hand. The touching point lies "ahead" of the wrist and "down" from it.
return {
    -- The heel and all five fingertips lie down while the knuckles stay arched.
    palm={
        {shape={0.286,0.308,0.359,0.432,-0.052,0.107,-0.180,0.091,0.077},tilt=-0.315,ahead=0.090,down=0.0205},
        {shape={0.276,0.264,0.287,0.315,0.056,0.136,-0.171,0.130,0.076},tilt=-0.275,ahead=0.078,down=0.0190},
    },
    -- A flat hand spreads its weight over a cloth. The knuckles stay just above it.
    cloth={
        {shape={-0.050,-0.009,0.050,0.050,-0.056,0.343,-0.187,0.500,0.269},tilt=-0.100,ahead=0.090,down=0.0276},
        {shape={-0.050,-0.006,0.050,0.050,-0.053,0.337,-0.130,0.516,0.273},tilt=-0.100,ahead=0.090,down=0.0235},
    },
    -- Index, middle and ring finger touch, the thumb and the wrist hover.
    tips={
        {shape={0.354,0.319,0.404,0.558,-0.033,0.063,-0.142,0.048,0.201},tilt=-0.084,ahead=0.165,down=0.0626},
        {shape={0.376,0.320,0.421,0.553,-0.036,0.057,-0.136,0.048,0.201},tilt=-0.068,ahead=0.138,down=0.0559},
    },
}
