-- The Breakers: the existing apartment houses keep plot, height and garden. Only their floors become homes.
-- The entrance stays on the garden path in the middle. Upstairs one flat fills the whole front with its terrace.
local six = {{"F2 H2 F2","C2 S1 E1 G2"},{{"F6","F2 S1 E1 F2"}}}
local seven = {{"F3 H1 F3","F5 S1 E1"},{{"F7","F5 S1 E1"}}}
local list = {}
for i,p in ipairs({
    {"17 Breaker Street",six},{"4 South Reach",six},{"23 Breaker Street",six},
    {"28 Belmont Drive",{{"F2 H1 F2","B1 S1 E1 G2"},{{"F5","C1 S1 E1 F2"}}}},
    {"8 Breaker Street",seven},{"31 Belmont Drive",seven},{"7 Tideway",seven},
}) do
    list[i] = {number=110+i,id="breakers-"..p[1]:lower():gsub(" ","-"),district="The Breakers",kind="villa",address=p[1],
        class="reich",resident=true,seed=17+i*29,ground=p[2][1],upper=p[2][2]}
end

return list
