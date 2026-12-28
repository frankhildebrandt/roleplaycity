local Options = require("games.linden.settings.options")

-- RPC_FILM lists the light effects of a render test, for example "hdr bloom". "aus" selects the efficient
-- renderer. Without the variable the defaults of the game apply.
return function(values)
    local graphics = Options.graphics(values or Options.read())
    local wanted = os.getenv("RPC_FILM")
    if wanted then
        for name in pairs(graphics.film) do graphics.film[name] = false end
        for name in wanted:gmatch("%a+") do
            assert(name == "aus" or graphics.film[name] ~= nil, "Unknown light effect " .. name)
            if name ~= "aus" then graphics.film[name] = true end
        end
    end
    return graphics
end
