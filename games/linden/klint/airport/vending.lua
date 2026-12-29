local stock = require("games.linden.economy.cigarettes").stock

-- The service point is just in front of the pull knobs, outside the solid cabinet.
local function machine(id, label, x, z, lift)
    return {
        id = id, name = "Zigarettenautomat", label = "Ironhook Field · " .. label,
        x = x, z = 13056 + z - 0.44, stock = stock,
        cabinet = {x = x, z = z, yaw = 180, lift = lift},
    }
end

return {
    machine("smokehall", "Telefone", 67.22, 9.5, 0.03),
    machine("smokeduty", "Inselbank", 91.4, 41.56, 0.03),
    machine("smoketaxi", "Taxistand", 94.35, -0.59, 0.043),
}
