-- What the city asks for a flat in 30 days, in cents: a basic charge and a price per square metre that follows the
-- category, rounded to whole five euros. A flat of a category without a price of its own costs as much as a middling one.
-- Garages and containers are priced the same way.
local Rent = {basic = 6000, slum = 400, arm = 550, mittel = 800, gehoben = 1200, reich = 1600, garage = 350, container = 200,
              step = 500}

function Rent.quote(unit)
    return math.floor((Rent.basic + unit.area * (Rent[unit.category] or Rent.mittel)) / Rent.step + 0.5) * Rent.step
end

return Rent
