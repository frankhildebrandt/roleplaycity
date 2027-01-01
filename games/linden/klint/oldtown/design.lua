local M = require("games.linden.scenery.materials")
local brick, plaster = M.exterior(M.brick), M.exterior(M.plaster)
local stone, iron = M.exterior(M.concrete), M.iron
local profiles = {
    warehouse = {
        walls={M.salt+0x794634, brick+0x7d4637, M.salt+0x59483c}, roof="gable", entrance="freight", fixture="hoist",
        trim=stone+0xa99a83, pier=brick+0x744132, base=M.salt+0x594638, frame=iron+0x293133,
        width=0.56, height=1.79, pitch=3, sash="cross",
    },
    foundry = {
        walls={brick+0x95583a, brick+0x65443c, M.salt+0x6a483d}, roof="steps", entrance="workshop",
        trim=stone+0xb5a284, pier=brick+0x844733, base=brick+0x59362b, frame=iron+0x28312e,
        width=0.79, height=2.19, pitch=4, sash="factory",
    },
    loft = {
        walls={stone+0x938e7d, plaster+0x63736c, brick+0x65443c}, roof="flat", entrance="side", fixture="tank",
        trim=iron+0x485752, pier=iron+0x364442, base=iron+0x38413f, frame=iron+0x2d3536,
        width=0.78, height=2, pitch=3.7, sash="factory",
    },
    walkup = {
        walls={brick+0x66392e, brick+0x8e5839, M.salt+0x704c3f}, roof="flat", entrance="lobby", fixture="stairs",
        trim=stone+0x877761, pier=brick+0x6a483d, base=M.salt+0x694134, frame=iron+0x3e3933,
        width=0.5, height=2.04, pitch=2.7, sash="double", cornice=true,
    },
    terrace = {
        walls={plaster+0x817c70, plaster+0x968363, brick+0x7b4b42}, roof="steps", entrance="side", fixture="bay",
        trim=stone+0xb5a88f, pier=stone+0xa49177, base=brick+0x4d392f, frame=iron+0x958974,
        width=0.57, height=1.77, pitch=3.1, sash="double",
    },
    workshop = {
        walls={M.exterior(M.planks)+0x555850, plaster+0x817565, M.salt+0x604138}, roof="ridge", entrance="freight",
        trim=iron+0x404a4a, pier=iron+0x4f5651, base=iron+0x353c3d, frame=iron+0x726857,
        width=0.68, height=1.56, pitch=3.6, sash="factory",
    },
    villa = {
        walls={brick+0x745143, plaster+0xaca08d, plaster+0xb8a38b}, roof="hip", entrance="lobby", fixture="balcony",
        trim=stone+0xb3a58e, pier=stone+0xada08a, base=iron+0x393e3d, frame=iron+0x293133,
        width=0.71, height=2.14, pitch=3.6, sash="cross",
    },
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

return function(b)
    local spec = b.design
    local kind = spec and spec.kind or kindFor(b)
    local p = profiles[kind]
    if spec then
        if not getmetatable(spec) then setmetatable(spec,{__index=p}) end
        p = spec
    end
    return p.wall or p.walls[math.floor(b.seed/17)%#p.walls+1],p
end
