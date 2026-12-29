local abs, min, max = math.abs, math.min, math.max

-- A small inland basin drains through a closed timber gate into a widening tidal cut.
-- Leave a six-metre crest across the channel for the gate and its service walkway.
return function(x, z, shore)
    if x < 1200 or x > 1680 or abs(z - 2536) > 250 then return shore end
    local half = 7 + max(0, x - 1546) * .076
    local cut = max(abs(z - 2536) - half, 1460 - x, 3 - abs(x - 1524))
    local basin = math.sqrt((x - 1460)^2 + (z - 2536)^2) - 14
    return min(shore, cut, basin)
end
