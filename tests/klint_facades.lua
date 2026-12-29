local design = require("games.linden.klint.oldtown.design")
local houses = require("games.linden.klint.oldtown").houses
local street, byAddress = {}, {}

for _, b in ipairs(houses) do
    if b.home then
        assert(not byAddress[b.address],b.address)
        byAddress[b.address] = {profile=b,wall=b.palette.stone}
    elseif not b.shed then
        local wall,p = design(b)
        assert(p.pitch>0 and p.width>0 and p.width<1 and p.height<3.1,b.address)
        assert(not byAddress[b.address],b.address)
        byAddress[b.address] = {profile=p,wall=wall}
    end
end

-- Neighbouring lots on the same side of the road should not repeat the same frontage.
for address,designAt in pairs(byAddress) do
    local number,road = address:match("^(%d+) (.+)$")
    local nextLot = number and byAddress[(tonumber(number)+2).." "..road]
    if nextLot then
        local a,b = designAt.profile,nextLot.profile
        assert(a.home~=b.home or a.variant~=b.variant or a.entrance~=b.entrance or a.roof~=b.roof or a.pitch~=b.pitch or designAt.wall~=nextLot.wall,address)
    end
end

-- A change to one of the twelve Anchor Street façades must not affect its neighbour.
for _, n in ipairs({118,120,122,124,126,128,125,127,129,131,133,135}) do
    local address = n.." Anchor Street"
    local house = assert(byAddress[address],address)
    local p = house.profile
    local key = table.concat({p.roof,p.entrance,p.sash,p.pitch},":")
    assert(p.kind and not street[key],address)
    street[key] = true
end
