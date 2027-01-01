-- Where the bins stand behind a quay house: metres from its middle towards the east, and their size with the crates.
-- The drawing and the collision share this place.
return function(seed)
    return seed % 2 == 0 and -0.35 or 0.64, {w = 2.22, d = 0.9, h = 1.1}
end
