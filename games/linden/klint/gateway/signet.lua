-- The mark of Bulkhead Freight: two bulkheads with an arrow between them, goods go through. Sizes in metres times the
-- scale, seen from +Z.
local mustard = 0xd8a032

return function(k, size, glow)
    local ink = (glow or 0) + mustard
    for s = -1, 1, 2 do k:box(s*0.44*size, 0, 0, 0.13*size, 0.9*size, 0.03, ink) end
    k:box(-0.1*size, 0, 0, 0.38*size, 0.17*size, 0.03, ink)
    k:tri(0.06*size, -0.25*size, 0.016, 0.32*size, 0, 0.016, 0.06*size, 0.25*size, 0.016, ink)
end
