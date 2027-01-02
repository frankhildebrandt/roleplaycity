-- What the city asks for a flat in 30 days, in cents: a basic charge and a price per square metre that follows the
-- category, rounded to whole five euros. A flat of a category without a price of its own costs as much as a middling one.
-- Garages and containers are priced the same way.
local rates = {slum = 400, arm = 550, mittel = 800, gehoben = 1200, reich = 1600, garage = 350, container = 200}
local basic, step = 6000, 500

return function(unit)
    return math.floor((basic + unit.area * (rates[unit.category] or rates.mittel)) / step + 0.5) * step
end
