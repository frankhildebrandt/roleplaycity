-- Repeatable rolls for one house. Each call gives the next number from 0 to sides-1.
return function(seed)
    local state = (seed*7919+104729)%2147483647
    return function(sides)
        state = (state*16807)%2147483647
        return math.floor(state/127)%sides
    end
end
