-- What a call from a public telephone costs, and how such a call looks to the person who is called. They see "name", and
-- "number" stands in for the one they never get to know. The price is in cents and can be set in the game, see rates.lua.
local Terms = {price = 100, number = "0", name = "Telefonzelle"}
-- The emergency numbers of the police and the hospital.
local free = {["1"] = true, ["2"] = true}

-- The price of a call. This is the only place that decides about it.
function Terms.cost(number)
    return free[number] and 0 or Terms.price
end

return Terms
