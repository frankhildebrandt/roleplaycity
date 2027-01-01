require("tests.consume.kinds")
require("tests.consume.server")
if not dedicated then
    require("tests.consume.pose")
    require("tests.consume.client")
end
