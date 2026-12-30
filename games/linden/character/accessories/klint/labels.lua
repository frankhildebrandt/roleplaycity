-- Keep the physical cut and the name on the shop ticket together.
return function(names, field)
    for _, item in ipairs(require("games.linden.character.klint.extras")) do
        local cut = item[3][field]
        if cut then
            assert(not names[cut], item[1])
            names[cut] = item[1]
        end
    end
end
