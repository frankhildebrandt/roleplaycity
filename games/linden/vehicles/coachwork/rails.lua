local foot = 0x1c2327

-- Two rails on feet along the roof in the accent colour or one of their own: their distance from the middle, both ends and
-- their height above the roof. From afar they lie on the roof without feet.
return function(body)
    local rails = body.shape.rails
    local x, from, to, rise = unpack(rails)
    local function at(z) return body.hull:roof(x, z)[2] end
    local top = math.max(at(from), at((from+to)/2), at(to)) + rise
    local low = body.near and top - 0.022 or math.min(at(from), at(to))
    for side = -1, 1, 2 do
        body.g:box(side*x, (low+top)/2, (from+to)/2, 0.034, top-low, to-from, rails.color or body.accent)
        for i = 1, body:steps(4, 0) do
            local z = from + 0.055 + (to-from-0.11)*(i-1)/3
            local base = math.min(at(z-0.055), at(z+0.055)) - 0.01
            body.g:box(side*x, (base+top-0.02)/2, z, 0.04, top-0.02-base, 0.11, foot)
        end
    end
end
