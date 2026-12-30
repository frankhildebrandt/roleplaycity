-- Shops inside the community buildings. Measurements run from the centre of the glazed entrance.
local corvane = {
    id="corvane", name="Corvane", description="Wäsche, Nachtmode und Lingerie · 25 Chain Street",
    service="shop", origin={x=629, z=11773, yaw=0}, x=629, z=11776.5, yaw=0,
}

-- The lingerie salon and its cabins count. The office passage behind them does not.
function corvane.sales(x, z)
    return math.abs(x) < 10.9 and z < -0.35 and z > -20.4
end

return {corvane}
