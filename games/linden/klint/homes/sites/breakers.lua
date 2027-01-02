-- The Breakers: the existing apartment houses keep plot, height and garden. Only their floors become homes.
-- The entrance stays on the garden path in the middle. Residents share the salons on the ground floor.
-- Every floor above is one residence. The suite counts the bays left of the stair and the lift.
-- The id of a house is permanent, contracts name it. A new address leaves it alone.
local five,six,seven = {"C1 H3 B1","G2 S1 E1 W1"},{"G2 H2 G2","G2 S1 E1 B2"},{"G2 H3 G2","G3 S1 E1 B2"}
local list = {}
for i,p in ipairs({
    {"breakers-17-breaker-street","17 Breaker Street",six},
    {"breakers-4-south-reach","4 South Reach",six},
    {"breakers-23-breaker-street","23 Breaker Street",six},
    {"breakers-28-belmont-drive","28 Belmont Drive",five},
    {"breakers-8-breaker-street","8 Breaker Street",seven},
    {"breakers-31-belmont-drive","31 Belmont Drive",seven},
    {"breakers-7-tideway","7 Tideway",seven},
}) do
    list[i] = {number=110+i,id=p[1],district="The Breakers",kind="villa",address=p[2],
        class="reich",resident=true,seed=17+i*29,ground=p[3],suite=p[3]==seven and 3 or 2}
end

return list
