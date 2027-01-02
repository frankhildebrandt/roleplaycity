local Goods = require("games.linden.economy.goods")
local Numbers = require("games.linden.creations.numbers")
-- Forget all created articles, like a program that has just started.
return function()
    for index = Numbers.first, Numbers.last do Goods[index], Goods[Numbers.id(index)] = nil, nil end
end
