local foot = 0x1c2327

-- Two rails on feet along the roof in the accent colour: their distance from the middle, both ends and their height
-- above the roof. From afar the feet become one plinth.
return function(body)
    local x, from, to, rise = unpack(body.shape.rails)
    local function at(z) return body.hull:roof(x, z)[2] end
    local top = math.max(at(from), at((from+to)/2), at(to)) + rise
    local feet = body:steps(4, 1)
    local length = body.near and 0.11 or to - from
    for side = -1, 1, 2 do
        body.g:box(side*x, top-0.011, (from+to)/2, 0.034, 0.022, to-from, body.accent)
        for i = 1, feet do
            local z = from + length/2 + (to-from-length)*(feet > 1 and (i-1)/(feet-1) or 0)
            local low = math.min(at(z-length/2), at(z+length/2)) - 0.01
            body.g:box(side*x, (low+top-0.02)/2, z, 0.04, top-0.02-low, length, foot)
        end
    end
end
