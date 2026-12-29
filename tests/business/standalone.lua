-- Run only the isolated service and tablet fixtures with a local LuaJIT.
package.path = "./?.lua;./?/init.lua"
require("tests.business")
print("PASS business")
