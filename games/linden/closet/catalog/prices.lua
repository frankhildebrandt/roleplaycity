local Corvane = require("games.linden.character.corvane")
local Harness = require("games.linden.character.harness")

-- Everyday prices in cents.
local Prices = {
    coat = 7900, jacket = 7900, top = 2900, outfit = 2500, vest = 1500, dress = 6900, costume = 6900, swim = 3900,
    bottom = 4900, skirt = 3900, shorts = 2900, trousers = 3900, bra = 2400, briefs = 1200, lower = 1200,
    swimTop = 2400, swimBottom = 1900, stockings = 1200, socks = 600, shoeCut = 6900, shoes = 4900, headwear = 2400,
    hat = 1900, mascotHead = 4900, eyewear = 3900, glasses = 2900, mask = 900, belt = 1900, armwear = 1900,
    gloves = 1900, neck = 2900, wristL = 3900, earL = 2900, ringL1 = 3900,
}
local bespoke, extra = 3, 1500

-- Shops round to the familiar ninety cents.
local function rounded(cents)
    return math.floor(cents / 100 + 0.5) * 100 - 10
end

function Prices.shop(kind, level)
    return rounded(Prices[kind.key] * level)
end

-- A set costs a tenth less than its parts.
function Prices.set(total)
    return rounded(total * 0.9)
end

-- Corvane and Thornbuckle price each cut individually.
function Prices.base(kind, cut)
    local cuts = kind.key == "harness" and Harness.cuts or Corvane.cuts[kind.key]
    local item = cuts and cuts[cut]
    return item and item.price or Prices[kind.key]
end

-- Apply the multiplier before adding the surcharge for each changed area or applique.
function Prices.tailor(kind, cut, choices)
    return Prices.base(kind, cut) * bespoke + extra * choices
end

Prices.highest = bespoke
return Prices
