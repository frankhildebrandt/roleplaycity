local Options = require("games.linden.settings.options")

-- RPC_FILM lists the light effects of a render test, for example "hdr bloom". "aus" selects the efficient
-- renderer. RPC_EDGES picks the step of the edge filter, counted from zero, and
-- RPC_SCALE the resolution of the scene as a share of the window. Without the variables the defaults of
-- the game apply. RPC_OFF lists switches outside the film to turn off, for example "casts grass".
return function(values)
    local graphics = Options.graphics(values or Options.read())
    graphics.antialias = tonumber(os.getenv("RPC_EDGES")) or graphics.antialias
    graphics.scale = tonumber(os.getenv("RPC_SCALE")) or graphics.scale
    for name in (os.getenv("RPC_OFF") or ""):gmatch("%a+") do
        assert(graphics[name] ~= nil, "Unknown switch " .. name)
        graphics[name] = false
    end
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
