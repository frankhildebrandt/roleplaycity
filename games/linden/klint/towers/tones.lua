-- Small differences in tone, so stones, panes and houses of one kind do not all look alike.
local Tones = {}

-- The same material in a lighter or darker colour.
function Tones.shade(color,factor)
    local tag = color-color%0x1000000
    local function channel(unit) return math.min(255,math.floor(math.floor(color/unit)%256*factor+0.5))*unit end
    return tag+channel(0x10000)+channel(0x100)+channel(1)
end

-- A fixed number from 0 to 1 for three whole numbers.
function Tones.share(a,b,c)
    local n = (a*a*47+a*101+b*7919+b*b*31+c*6151)%65521
    return (n*n+n*89)%65521/65521
end

return Tones
