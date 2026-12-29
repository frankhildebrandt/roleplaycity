require("tests.business.chain")
require("tests.business.failure")
require("tests.business.contacts")
require("tests.business.contracts")
require("tests.business.limits")
if os.ensureDirectory then require("tests.business.persistence") end
if net then require("tests.business.network") end
if not dedicated then require("tests.business.ui") end
