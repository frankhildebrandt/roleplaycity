-- What stands on a roof in each quarter. Age and use of the houses set the tone that the quarter shows from the air:
-- silver paint and washing in Slate Row, gravel and ball courts in Ashbank, studio glass in the mills, rusty sheets
-- along the quays, paved terraces at the park and white ballast downtown.
local Glass = require("games.linden.scenery.rooftops.glass")
local Houses = require("games.linden.scenery.rooftops.houses")
local Life = require("games.linden.scenery.rooftops.life")
local Machines = require("games.linden.scenery.rooftops.machines")
local Towers = require("games.linden.scenery.rooftops.towers")
local Programmes = {}

-- Calm roofs carry the first entries only. The number of extras for the others grows with the area.
Programmes.styles = {
    tenement = {
        roofing = {"silver","silver","bitumen","silver","bitumen"},
        base = {{Houses.stairhead},{Houses.stacks,edge=true},{Houses.stack,edge=true,chance=0.6}},
        extras = {{Houses.tank,chance=0.45},{Life.washing,chance=0.5},{Glass.lantern,chance=0.6},{Life.loft,chance=0.28},
            {Life.garden,chance=0.22},{Life.grill,chance=0.3},{Machines.coolers,chance=0.3}},
        fine = {{Machines.dishes,chance=0.7},{Machines.vents},{Machines.aerial,edge=true},{Machines.hatch,chance=0.5},{Machines.vents}},
    },
    estate = {
        roofing = {"gravel","gravel","bitumen","gravel","ballast"},
        base = {{Houses.lift},{Houses.shaft},{Houses.shaft,chance=0.5}},
        extras = {{Machines.chiller,chance=0.6},{Life.court,chance=0.3},{Machines.solar,chance=0.3},{Houses.tank,chance=0.3},
            {Life.garden,chance=0.22},{Life.washing,chance=0.3},{Life.sundeck,chance=0.25},{Glass.domes,chance=0.4}},
        fine = {{Machines.dishes},{Machines.vents},{Machines.dishes,chance=0.5},{Machines.aerial,edge=true},{Machines.vents}},
    },
    loft = {
        roofing = {"bitumen","silver","bitumen","bitumen","gravel"},
        base = {{Houses.lift},{Glass.gallery,chance=0.8},{Glass.gallery,follow=true,gap=0.9,chance=0.6}},
        extras = {{Houses.tank,chance=0.6},{Houses.tank,follow=true,gap=0.3,chance=0.3},{Machines.trunk,chance=0.45},{Machines.array,chance=0.3},
            {Life.garden,chance=0.3},{Life.sundeck,chance=0.35},{Glass.lantern,chance=0.4},{Machines.coolers,chance=0.6}},
        fine = {{Machines.pipes,edge=true},{Machines.vents},{Machines.hatch},{Machines.vents},{Machines.aerial,chance=0.4}},
    },
    quay = {
        roofing = {"rust","bitumen","rust","silver","bitumen"},
        base = {{Houses.stairhead},{Houses.stack,edge=true},{Glass.domes,chance=0.5}},
        extras = {{Houses.keg,chance=0.45},{Machines.duct,chance=0.5},{Machines.cooler,chance=0.6},{Glass.lantern,chance=0.5},
            {Life.loft,chance=0.16},{Life.grill,chance=0.2},{Houses.shaft,chance=0.4}},
        fine = {{Machines.vents},{Machines.vents},{Machines.pipes,edge=true},{Machines.aerial,chance=0.6},{Machines.hatch}},
    },
    luxury = {
        roofing = {"pavers","ballast","pavers","lead","ballast"},
        base = {{Houses.lift},{Machines.screen},{Glass.strip,chance=0.6}},
        extras = {{Life.sundeck,chance=0.6},{Life.garden,chance=0.6},{Life.sedum(7,4.5),chance=0.5},{Life.sedum(5,3.5),chance=0.4},
            {Glass.strip,chance=0.5},{Houses.tank,chance=0.15}},
        fine = {{Machines.vents},{Machines.dishes,chance=0.3}},
    },
    oldtown = {
        roofing = {"lead","bitumen","silver","rust","bitumen","gravel"},
        base = {{Houses.stairhead,edge=true,chance=0.6},{Machines.hatch},{Houses.stack,edge=true,chance=0.5}},
        extras = {{Glass.lantern,chance=0.7},{Life.washing,chance=0.5},{Life.garden,chance=0.35},{Houses.keg,chance=0.3},
            {Life.grill,chance=0.45},{Life.loft,chance=0.3},{Machines.cooler,chance=0.5}},
        fine = {{Machines.vents},{Machines.dishes,chance=0.5},{Machines.aerial,edge=true,chance=0.7}},
    },
    seaside = {
        roofing = {"ballast","green","ballast","pavers","green"},
        base = {{Machines.screen},{Glass.strip},{Glass.strip,follow=true,gap=1.1},{Life.sedum(8,4),chance=0.8}},
        extras = {{Life.sedum(5,3.5),chance=0.8},{Life.deck(6,3.4),chance=0.7},{Machines.solar,chance=0.5},{Life.sedum(3.4,2),chance=0.8}},
        fine = {{Glass.slit},{Machines.hatch}},
    },
    villa = {
        roofing = {"ballast","green","pavers"},
        base = {{Glass.strip},{Machines.screen,edge=true,chance=0.7},{Life.sedum(5,3.5),chance=0.7}},
        extras = {{Glass.slit,chance=0.7},{Life.sedum(3.4,2),chance=0.8},{Machines.solar,chance=0.4}},
        fine = {{Glass.slit,chance=0.6},{Machines.hatch,chance=0.6}},
    },
    works = {
        roofing = {"bitumen"},
        base = {{Machines.chiller},{Glass.domes},{Glass.domes,follow=true,gap=0.9,chance=0.6}},
        extras = {{Machines.trunk,chance=0.7},{Machines.coolers,chance=0.7},{Machines.array,chance=0.4},{Houses.shaft,chance=0.7},
            {Machines.duct,chance=0.5}},
        fine = {{Machines.pipes,edge=true},{Machines.vents},{Machines.hatch},{Machines.vents}},
    },
}

-- What neighbours share on a roof with a door to it, in the order of the quarter's taste. Hotels run a bar up there.
Programmes.shared = {
    tenement = {{Life.washing},{Life.garden},{Life.grill},{Life.loft,edge=true}},
    estate = {{Life.court,edge=true},{Life.sundeck},{Life.garden},{Life.washing}},
    loft = {{Life.sundeck},{Life.garden},{Life.grill}},
    quay = {{Life.grill},{Life.washing},{Life.loft,edge=true}},
    luxury = {{Life.sundeck},{Life.garden},{Life.sedum(5,3.5),edge=true},{Life.sundeck}},
    hotel = {{Life.bar},{Life.sundeck}},
}
Programmes.service = {{Machines.coolers,edge=true},{Houses.shaft,edge=true},{Machines.solar,edge=true},{Machines.dishes,edge=true},
    {Machines.vents,edge=true},{Machines.aerial,edge=true}}


-- The mills carry sheds. Only the strips beside them are free.
Programmes.mill = {{Machines.trunk,edge=true},{Houses.shaft,edge=true},{Machines.chiller,edge=true,chance=0.6},
    {Machines.pipes,edge=true},{Machines.vents,edge=true}}

-- Set back storeys of a tower and the strips beside its crown.
Programmes.setback = {{Machines.screen,chance=0.6},{Life.sundeck,chance=0.35},{Life.sedum(5,3.5),chance=0.6},{Machines.coolers,chance=0.5},
    {Glass.strip,chance=0.5},{Life.sedum(3.4,2),chance=0.6},{Machines.vents},{Machines.hatch}}
Programmes.summit = {{Towers.cradle,edge=true},{Towers.beacon,edge=true},{Towers.beacon,edge=true},{Machines.coolers,chance=0.7},{Machines.vents}}

-- People need more room between the pieces than machines do.
function Programmes.terrace(style,seed,area)
    local shared,list = Programmes.shared[style] or Programmes.shared.estate,{}
    local turn = math.floor(seed/7)
    for i=1,math.min(#shared,1+math.floor(area/130)) do list[i] = shared[(turn+i)%#shared+1] end
    for _,entry in ipairs(Programmes.service) do list[#list+1] = entry end
    for i,entry in ipairs(list) do list[i] = setmetatable({gap=0.95},{__index=entry}) end
    return list,turn%2==0 and "pavers" or "silver"
end

-- The list for one house. Two of five roofs stay calm.
function Programmes.of(style,seed,area)
    local p = Programmes.styles[style] or Programmes.styles.estate
    local list,turn = {},math.floor(seed/7)
    local count = turn%5<2 and 0 or 1+math.floor(area/130)
    for _,entry in ipairs(p.base) do list[#list+1] = entry end
    for i=1,math.min(#p.extras,2*count) do list[#list+1] = p.extras[(turn+i*3)%#p.extras+1] end
    for _,entry in ipairs(p.fine) do list[#list+1] = entry end
    return list,p.roofing[math.floor(seed/11)%#p.roofing+1]
end

return Programmes
