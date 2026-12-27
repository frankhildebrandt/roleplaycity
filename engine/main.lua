package.path = "./?.lua;./?/init.lua"

local function options()
    local config = {game = "linden", host = "127.0.0.1", port = 27180, name = "Alex", slot = 0}
    for i = 2, #arg, 2 do
        local name, value = arg[i]:match("^%-%-([%w_]+)$"), arg[i + 1]
        assert(name and value, "Expected --option value")
        if name == "port" or name == "slot" then
            config[name] = assert(tonumber(value), "Expected number for --" .. name)
        elseif name == "game" or name == "name" or name == "host" then
            config[name] = value
        else
            error("Unknown option " .. arg[i])
        end
    end
    assert(config.game:match("^[%w_]+$"), "Invalid game package")
    assert(config.port >= 1 and config.port <= 65535 and config.port % 1 == 0, "Invalid port")
    assert(config.slot == 0 or config.slot == 1 or config.slot == 2, "Invalid slot")
    return config
end

local mode = arg[1]
if mode == "test" then
    require("tests.run")
elseif mode == "check3d" then
    require("tests.graphics")
elseif mode == "server" or mode == "client" or mode == "pair" then
    local config = options()
    local game = require("games." .. config.game)
    if mode == "pair" then
        require("tests.pair")(game, config)
    else
        require("engine." .. mode).run(game, config)
    end
else
    print("roleplaycity server [--host 127.0.0.1] [--port 27180] [--game linden]")
    print("roleplaycity client [--name Alex] [--slot 0|1|2] [--host 127.0.0.1] [--port 27180] [--game linden]")
    print("roleplaycity test")
    if mode and mode ~= "--help" then error("Unknown mode " .. mode) end
end
