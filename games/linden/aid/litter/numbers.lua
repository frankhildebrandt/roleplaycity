-- A stretcher is a bed on wheels. Whoever lies on it holds the number of a bed, and whoever pushes it holds the number
-- of a load, so every rule for both already applies. All placed beds and loads stay far below these numbers.
local Numbers = {most = 30, beds = 1900, loads = 2000}

-- The stretcher somebody lies on, or nothing.
function Numbers.lying(state)
    return state.bed and state.bed > Numbers.beds and state.bed - Numbers.beds or nil
end

-- The stretcher somebody pushes, or nothing.
function Numbers.pushing(state)
    return state.carry and state.carry > Numbers.loads and state.carry - Numbers.loads or nil
end

return Numbers
