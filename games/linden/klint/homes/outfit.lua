local Placing = require("games.linden.klint.homes.placing")
local orders = {{{1}},{{1,2},{2,1}},{{1,2,3},{1,3,2},{2,3,1}}}

local function lists(ctx)
    local room,level = ctx.room,ctx.level
    return {room.rects,room.goals,level.items,level.solids,level.seats}
end

local function mark(ctx)
    local counts = {}
    for i,list in ipairs(lists(ctx)) do counts[i] = #list end
    return counts
end

local function undo(ctx,counts)
    for i,list in ipairs(lists(ctx)) do
        for n=#list,counts[i]+1,-1 do list[n] = nil end
    end
end

-- Gives the number of pieces that found a place.
local function attempt(ctx,set,order)
    for count,i in ipairs(order) do
        if not Placing.lean(ctx,set[i].id,true,{use="front",scale=set[i].scale}) then return count-1 end
    end
    return #order
end

-- Starting at another wall helps only if the first piece fits at all.
local function arrange(ctx,set,order,before)
    for turn=0,7 do
        ctx.seed = ctx.base+turn
        local count = attempt(ctx,set,order)
        if count==#set then return true end
        undo(ctx,before)
        if count==0 then return false end
    end
end

-- Equipment nobody can live without. Of these sets the first one stands complete, whatever wall and corner it takes.
-- Only the smallest set is worth trying in every order.
return function(ctx,sets)
    local before = mark(ctx)
    for i,set in ipairs(sets) do
        for turn,order in ipairs(orders[#set]) do
            if (turn==1 or i==#sets) and arrange(ctx,set,order,before) then return end
        end
    end
    local s = ctx.room.space
    error(("No room for the equipment of the %s at %.1f / %.1f in %s on level %d"):format(s.kind,s.x1,s.z1,ctx.level.building.id,ctx.level.number))
end
