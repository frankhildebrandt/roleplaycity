-- The rooms behind the painted panes. Windows of one group belong to the same room. Beside a real shop the glass stays plain.
local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Panes = {}
local blank = M.glass+0x39464d

function Panes.new(b,offset,side,whole,ground)
    if ground and b.store then return function() return blank end end
    local plan,seed,known = whole and Rooms.plan(b,ground),b.seed+math.floor(offset*19)+(side and 43 or 0),{}
    return function(a,row)
        local key = math.floor(a.x*5+seed+row.floor*7)
        if plan then
            known[row.floor] = known[row.floor] or {}
            return Rooms.tint(plan,key,known[row.floor])
        end
        return (key%7<2 and M.lit or M.glass)+0x3e4e53
    end
end

return Panes
