package.path = "./?.lua;./?/init.lua"

local function options(mode)
    local launcher = mode == "play" or mode == "check"
    local config = {game = "linden", host = "127.0.0.1", port = 27180, name = launcher and "Frank" or "Alex", slot = 0}
    for i = 2, #arg, 2 do
        local name, value = arg[i]:match("^%-%-([%w_]+)$"), arg[i + 1]
        assert(name and value, "Expected --option value")
        if name == "port" or name == "slot" or name == "share" or name == "shares" then
            config[name] = assert(tonumber(value), "Expected number for --" .. name)
        elseif name == "lan" and launcher then
            config.lan, config.host = true, value
        elseif name == "game" or name == "name" or (name == "host" and not launcher) then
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

if dedicated then
    if arg[1] == "--help" then
        print("roleplaycity-server [server] [--host 127.0.0.1] [--port 27180] [--game linden]")
        return
    end
    if arg[1] ~= "server" and arg[1] ~= "test" then table.insert(arg, 1, "server") end
end

local mode = arg[1] or "play"

-- These two only ever build geometry to take notes of it. Begin before any module can make a model without them. They shape
-- nothing themselves, so they do not belong to the sources of the world. Otherwise each would list what the other lacks.
if mode == "bake" or mode == "index" then
    WorldCache.note(true)
    require(mode == "bake" and "engine.bake" or "engine.bake.index")
    require("engine.bake.sources")
end

-- Leave room for both city streaming and outfit animation. Short-lived setup loops need no traces.
if mode == "client" or mode == "pair" or mode == "check3d" or mode == "labor" or mode == "bake" or mode == "index" then
    require("jit.opt").start("maxtrace=16384", "maxmcode=16384", "hotloop=200", "hotexit=64", "maxside=40")
end

if mode == "checkpack" then
    local services = require("games.linden.packages.services")
    local spec, err = require("engine.packages.source").compile(arg[2], services)
    if not spec then error(err, 0) end
    io.write(spec.code)
elseif mode == "test" then
    require("tests.run")
elseif mode == "check3d" then
    require("tests.graphics")
elseif mode == "labor" then
    require("games.linden.labor.solo").run(arg[2] or "lotse")
elseif mode == "workshop" then
    require("games.linden.workshop").run()
elseif mode == "bake" then
    WorldCache.yield()
    local directory = assert(table.remove(arg, 2), "Name a directory for the baked world")
    local plan = require("games." .. options(mode).game .. ".baked")
    require("engine.bake").run(directory, plan, WorldCache.focus)
elseif mode == "index" then
    local directory = assert(table.remove(arg, 2), "Name a directory for the index")
    local config = options(mode)
    local plan, Index = require("games." .. config.game .. ".baked"), require("engine.bake.index")
    local path = directory .. "/" .. plan.index:match("[^/]+$")
    if config.share then
        Index.share(path .. "." .. config.share, plan, config.share - 1, config.shares)
    else
        Index.write(directory, path, config.game, plan, config.shares or 4)
    end
elseif mode == "client" then
    require("engine.client").run(options(mode))
elseif mode == "play" or mode == "check" or mode == "server" or mode == "pair" then
    local config = options(mode)
    local game = require("games." .. config.game)
    if mode == "pair" then
        require("tests.pair")(game, config)
    else
        require("engine.launch")(game, config, mode)
    end
else
    print("roleplaycity [play|check] [--lan LOCAL_IP] [--port 27180] [--game linden]")
    print("roleplaycity server [--host 127.0.0.1] [--port 27180] [--game linden]")
    print("roleplaycity client [--name Alex] [--slot 0|1|2] [--host 127.0.0.1] [--port 27180] [--game linden]")
    print("roleplaycity bake DIRECTORY [--game linden] | index DIRECTORY [--shares 4] [--game linden]")
    print("roleplaycity checkpack <id> | workshop [id] | labor [id]")
    print("roleplaycity test | check3d [portraits|workshop|devices|weather|station|benchmark]")
    if mode ~= "--help" then error("Unknown mode " .. mode) end
end
