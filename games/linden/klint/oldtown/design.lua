local Paints = require("games.linden.klint.oldtown.paints")
local iron = require("games.linden.scenery.materials").iron+0x303739
local floor = math.floor

-- Proportions of each kind of building and the forms its stonecutters, joiners and tinsmiths had to offer. A width is the
-- share of a bay taken by its window. Tall houses have a raised main floor and low rooms under the roof.
local profiles = {
    warehouse = {roof="gable", entrance="freight", fixture="hoist", width=0.56, height=1.79, pitch=3, sash="cross",
        lintels={"arch","soldier","flat"}, grounds={"strip"}},
    foundry = {roof="steps", entrance="workshop", width=0.79, height=2.19, pitch=4, sash="factory",
        lintels={"flat"}, crowns={"stepped","cornice","pediment"}, grounds={"strip"}},
    loft = {roof="flat", entrance="side", fixture="tank", width=0.78, height=2, pitch=3.7, sash="factory", iron=true,
        lintels={"flat"}, grounds={"strip","timber"}, cornice=true},
    walkup = {roof="flat", entrance="lobby", fixture="stairs", width=0.5, height=2.04, pitch=2.7, sash="double",
        lintels={"hood","arch","keystone","pediment"}, grounds={"timber","punched","timber"}, cornice=true, tall=true},
    terrace = {roof="steps", entrance="side", fixture="bay", width=0.57, height=1.77, pitch=3.1, sash="double",
        lintels={"flat","keystone","hood","arch"}, crowns={"cornice","pediment","cornice","stepped"},
        grounds={"punched","punched","timber"}, tall=true},
    workshop = {roof="ridge", entrance="freight", width=0.68, height=1.56, pitch=3.6, sash="factory",
        lintels={"soldier"}, grounds={"strip"}},
    villa = {roof="hip", entrance="lobby", fixture="balcony", width=0.71, height=2.14, pitch=3.6, sash="cross",
        lintels={"flat"}, grounds={"punched"}},
}
local types = {
    quay={"warehouse","loft","walkup","foundry","terrace","workshop"},
    loft={"loft","foundry","workshop","warehouse","walkup","terrace"},
    tenement={"walkup","terrace","warehouse","loft"},
    estate={"terrace","walkup","loft","foundry"},
    luxury={"villa","terrace","villa","loft"},
}
local docks = {"warehouse","foundry","workshop"}

-- Adjacent lots draw from different halves of the street palette. Missing lots do not renumber it.
local function kindFor(b)
    if b.berth then return docks[b.seed%#docks+1] end
    local choices = types[b.style]
    local number = tonumber(b.address:match("^%d+"))
    local pair = math.floor(b.seed/37)%(#choices/2)
    return choices[2*pair+math.floor(number/2)%2+1]
end

local finishes = {"clay","port","chalk","oxide","smoke"}
-- One window in so many keeps an air conditioner. The first number stands for a house without any.
local cooling = {1e9,17,9,6}
local looks = setmetatable({},{__mode="k"})

local function pick(list,number)
    return list[floor(number)%#list+1]
end

-- One seed settles the whole house, so it looks the same from every distance and after every start.
local function compose(b)
    local spec,seed = b.design or {},b.seed
    local p = {}
    for key,value in pairs(profiles[spec.kind or kindFor(b)]) do p[key] = value end
    for key,value in pairs(pick(Paints.finishes[spec.finish or pick(finishes,seed/17)],seed/29)) do p[key] = value end
    p.party = p.party or floor(seed/31)%4==0 and p.wall or pick(Paints.party,seed/5)
    p.closed = floor(seed/83)%3==0 and floor(seed/13)%3+1
    p.lintel,p.ground = pick(p.lintels,seed/7),pick(p.grounds,seed/11)
    p.crown = p.crowns and pick(p.crowns,seed/19)
    p.belt = pick({p.trim,p.base,p.wall},seed/43)
    p.tall = p.tall and floor(seed/3)%3>0
    p.shutters = p.sash=="double" and floor(seed/61)%5==0
    p.ivy = p.sash=="double" and floor(seed/53)%11==0
    p.fixture = p.fixture~="bay" and p.fixture or floor(seed/23)%3>0 and "bay" or nil
    p.boarded = p.sash=="double" and floor(seed/71)%9==0
    p.cooling = pick(cooling,seed/67)
    p.metal = pick({p.paint,iron,iron},seed/47)
    for key,value in pairs(spec) do p[key] = value end
    p.pier = p.pier or p.iron and p.trim or p.wall
    return p
end

return function(b)
    local p = looks[b]
    if not p then
        p = compose(b)
        looks[b] = p
    end
    return p.wall,p
end
