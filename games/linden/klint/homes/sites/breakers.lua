-- The Breakers: the existing apartment houses keep plot, height and garden. Only their floors become homes.
-- The entrance stays on the garden path in the middle. Residents share the salons on the ground floor.
-- Every floor above is one residence. The suite counts the bays left of the stair and the lift.
local five,six,seven = {"C1 H3 B1","G2 S1 E1 W1"},{"G2 H2 G2","G2 S1 E1 B2"},{"G2 H3 G2","G3 S1 E1 B2"}
local list = {}
for i,p in ipairs({
    {"17 Breaker Street",six},{"4 South Reach",six},{"23 Breaker Street",six},{"28 Belmont Drive",five},
    {"8 Breaker Street",seven},{"31 Belmont Drive",seven},{"7 Tideway",seven},
}) do
    list[i] = {number=110+i,id="breakers-"..p[1]:lower():gsub(" ","-"),district="The Breakers",kind="villa",address=p[1],
        class="reich",resident=true,seed=17+i*29,ground=p[2],suite=p[2]==seven and 3 or 2}
end

return list
