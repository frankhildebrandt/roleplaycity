local Parcels = require("games.linden.klint.oldtown.parcels")
local M = require("games.linden.scenery.materials")
local brick,plaster = M.exterior(M.brick),M.exterior(M.plaster)
local stone,iron = M.exterior(M.concrete),M.iron

-- These surveyed lots keep their entrances and footprints when neighbouring streets change.
return function(index,houses)
    local function house(number,x,z,yaw,w,d,floors,seed,design)
        local b = Parcels.box(x,z,w,d,math.cos(yaw),math.sin(yaw))
        b.plaque = (seed%2==0 and 1 or -1)*(w/2-0.31)
        b.number,b.address = tostring(number),number.." Anchor Street"
        assert(Parcels.clear(index,b),b.address)
        b.kind,b.style,b.seed = "block","quay",seed
        b.floors,b.h,b.design = floors,3.95+(floors-1)*3.1,design
        Parcels.reserve(index,b)
        houses[#houses+1] = b
    end

    local south,north = 2.54288382,-0.59870883
    house(118,54.478,12800.981,2.63469395,14.89,21,4,63462,
        {kind="warehouse", wall=M.salt+0x704135})
    house(120,68.504,12804.741,2.60347365,10.3174,12,5,38798,
        {kind="terrace", wall=plaster+0x8c8069, roof="flat", pitch=3.35})
    house(122,78.679,12813.049,south,13.67,15,6,30791,
        {kind="walkup", wall=brick+0x834333, entrance="side", pitch=2.6})
    house(124,88.968,12822.622,south,13.06,20,4,21521,
        {kind="foundry", wall=stone+0x938775, height=2.24, pier=iron+0x3b4a49, base=stone+0x675e55})
    house(126,100.343,12827.357,south,10.01,15,3,55836,
        {kind="workshop", wall=M.exterior(M.planks)+0x4e5e58, entrance="side", awning=true})
    house(128,112.429,12837.394,south,13.67,19,3,29920,
        {kind="loft", wall=stone+0x8d8376, entrance="workshop"})

    house(125,74.526,12777.307,-0.50689870,10.62,14,4,55317,
        {kind="walkup", wall=M.salt+0x6d493e, roof="steps"})
    house(127,88.909,12782.830,-0.57281575,16.72,20,3,5654,
        {kind="workshop", wall=plaster+0x918b73, entrance="workshop", roof="gable"})
    house(129,101.681,12790.041,north,10.62,21,4,62727,
        {kind="warehouse", wall=brick+0x8c5639, roof="ridge", pitch=3.4})
    house(131,109.488,12800.548,north,13.06,14,5,42685,
        {kind="loft", wall=plaster+0x61706a, awning=true})
    house(133,123.570,12806.185,north,15.5,19,4,48032,
        {kind="terrace", wall=brick+0x5e4039, entrance="lobby", pitch=3.7})
    house(135,137.806,12814.844,north,16.72,21,3,55769,
        {kind="foundry", wall=M.salt+0x79594b, entrance="freight", roof="flat"})
end
