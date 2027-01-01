local min, max = math.min, math.max

-- Ease from 0 to 1 with zero speed at both ends. Values outside of that range stay at its ends.
return function(t)
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
end
