-- Numbers from 0 to 1 that depend on the seed alone, so a roof looks the same on every level and for everybody.
return function(seed)
    local state = (math.floor(seed)*173+4519)%65521
    return function()
        state = (state*16807+1879)%65521
        return state/65521
    end
end
