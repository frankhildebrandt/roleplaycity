local Pieces = require("games.linden.klint.homes.pieces")
local Placing = require("games.linden.klint.homes.placing")
local ahead,put,settle,shape = Placing.ahead,Placing.put,Placing.settle,Placing.shape
local Ensembles = {}

-- What belongs beside a piece that has found its place.
function Ensembles.lounge(ctx,place)
    local id = Pieces.pick(Pieces.tables[ctx.class],ctx.seed+3)
    local rug = Pieces.pick(Pieces.rugs[ctx.class],ctx.seed)
    local x,z = ahead(place,1.35)
    if rug~="-" then
        local w,d = Placing.footprint(shape(ctx.objects,rug).bounds,place.yaw)
        local room = ctx.room
        if x-w/2>room.x1 and x+w/2<room.x2 and z-d/2>room.z1 and z+d/2<room.z2 then
            put(ctx.level,ctx.objects,rug,x,z,place.yaw,0.004,nil,room.space)
        end
    end
    if id~="-" then settle(ctx,id,x,z,place.yaw) end
end

function Ensembles.screen(ctx,place)
    if place.id~="lotsen_lowboard" then return end
    put(ctx.level,ctx.objects,"lotsen_fernseher",place.x,place.z,place.yaw,0.62,nil,ctx.room.space)
end

function Ensembles.dining(ctx,place)
    local id = Pieces.stool[ctx.class]
    local long = place.w>1.5
    local count = place.w>2.5 and 3 or long and 2 or 1
    for side=-1,1,2 do
        for i=1,count do
            local x,z = ahead(place,side*(place.d/2+0.22),(i-(count+1)/2)*place.w/count)
            settle(ctx,id,x,z,place.yaw+(side>0 and math.pi or 0))
        end
    end
end

function Ensembles.bed(ctx,place)
    if place.id=="story_schlafsack" or place.id=="wald_eisenbett" then return end
    for side=-1,1,2 do
        local x,z = ahead(place,-place.d/2+0.27,side*(place.w/2+0.31))
        local stand = settle(ctx,"motel_nachttisch",x,z,place.yaw)
        if stand and side==1 then
            put(ctx.level,ctx.objects,"klint_wohn_tischlampe",stand.x,stand.z,place.yaw,0.57,nil,ctx.room.space)
        end
    end
end

function Ensembles.desk(ctx,place)
    if place.id~="eigenheim_schreibtisch" then return end
    local x,z = ahead(place,0.72)
    settle(ctx,"polizei_drehstuhl",x,z,place.yaw+math.pi)
    put(ctx.level,ctx.objects,"polizei_schreibtischlampe",place.x,place.z,place.yaw,0.76,nil,ctx.room.space)
end

return Ensembles
