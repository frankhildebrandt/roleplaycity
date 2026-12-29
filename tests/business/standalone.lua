-- Run only the isolated service and tablet fixtures with a local LuaJIT.
package.path = "./?.lua;./?/init.lua"
package.preload["engine.archive"] = function()
    return {new = function(_, name) assert(name == "business") end}
end
package.preload["games.linden.life.identity"] = function()
    return function(p) return p.name .. (p.resetUsed and "-1" or "-0") end
end
require("tests.business")
print("PASS business")
