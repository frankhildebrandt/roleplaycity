if arg and arg[3] == "network" then return require("tests.housing.network") end

require("tests.housing.floor")
require("tests.housing.leases")
require("tests.housing.purchase")
require("tests.housing.doors")
require("tests.housing.threshold")
require("tests.housing.furnishing")
require("tests.housing.client")
require("tests.housing.app")
if net then require("tests.housing.network") end
