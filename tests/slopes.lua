-- Steep ground: nobody walks up a cliff, nobody hangs on one, and every route on foot keeps its grade.
for _, part in ipairs({"cliff", "slide", "routes", "stairs"}) do require("tests.slopes." .. part) end
