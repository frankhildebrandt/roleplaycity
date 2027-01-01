require("tests.litter.server")
require("tests.litter.network")
require("tests.litter.custody")
if not dedicated then
    require("tests.litter.keys")
    require("tests.litter.lying")
end
