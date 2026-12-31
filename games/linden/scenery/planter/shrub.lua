local Foliage = require("games.linden.scenery.nature.foliage")

-- Root one evergreen mound in the earth at the given place. Its widest part lies low, so no rim floats above the soil.
-- The root opens the gaps between the leaves and damps the wind towards the foot. Near mounds hide a core of the given
-- number of sides behind loose leaves. Distant ones keep only leaves, because the gaps would show an empty core.
return function(g, x, y, z, w, height, phase, colors, sides, leaves)
    local middle, half = y + 0.375*height, 0.625*height
    g:plant(x, y, z, height, 1.2)
    if leaves then Foliage.tuft(g, x,middle,z, w,half, phase, colors, 3, sides, true) end
    Foliage.spray(g, x,middle,z, 1.1*w,1.15*half, phase, colors, 3, leaves or 2*sides)
    g:still()
end
