local Wall = require("games.linden.klint.homes.dressing.things.wall")
local Hung = {}
-- Half width, lower and upper edge and depth of everything that hangs, as the search for a free place needs them.
local sizes = {
    clock={0.18,1.77,2.13,0.05},calendar={0.16,1.33,1.79,0.03},shelf={0.46,1.38,2.3,0.25},larder={0.44,1.5,2.05,0.22},
    rail={0.4,1.36,1.76,0.08},coats={0.52,0.6,1.9,0.24},mirror={0.26,0.74,1.86,0.04},gallery={0.5,1.3,1.85,0.03},
    poster={0.33,1.1,2,0.02},weaving={0.44,1,1.99,0.05},towel={0.34,0.76,1.35,0.12},cabinet={0.29,1.3,1.99,0.13},
    keyboard={0.19,1.3,1.6,0.06},board={0.56,1.1,1.9,0.06},extinguisher={0.13,0.7,1.3,0.2},meters={0.44,1.05,2.1,0.14},
    tag={0.45,1,1.6,0.01},
}
-- One thing of every group hangs in the room, as long as it finds a place. Groups without a match stay empty.
local rooms = {
    living={reich={{"gallery"}},gehoben={{"gallery","shelf","mirror"},{"clock","shelf"}},
        mittel={{"shelf","gallery","weaving"},{"clock","poster","shelf"},{"calendar","gallery"}},
        arm={{"shelf","poster"},{"clock","calendar"},{"poster","weaving"}},slum={{"poster"},{"poster","calendar"}}},
    bed={reich={{"mirror"}},gehoben={{"gallery","mirror"},{"shelf","weaving"}},mittel={{"mirror","shelf","weaving"},{"gallery","poster"}},
        arm={{"poster","shelf"},{"coats"}},slum={{"poster","coats"}}},
    study={reich={{"shelf"}},gehoben={{"shelf"},{"clock"}},mittel={{"shelf"},{"calendar"}},arm={{"shelf"}},slum={{"poster"}}},
    kitchen={reich={},gehoben={{"larder"},{"clock"}},mittel={{"larder","rail"},{"calendar","clock"}},
        arm={{"larder","rail"},{"calendar"}},slum={{"rail"}}},
    hall={reich={{"mirror"}},gehoben={{"coats"},{"mirror"},{"keyboard"}},mittel={{"coats"},{"mirror","gallery"},{"keyboard"}},
        arm={{"coats"},{"keyboard","calendar"}},slum={{"coats"}}},
    bath={reich={{"towel"}},gehoben={{"towel"},{"cabinet"}},mittel={{"towel"},{"cabinet"}},arm={{"towel"},{"cabinet"}},slum={}},
}

function Hung.one(places,dice,name)
    local size = sizes[name]
    local k = places:hang(dice,size[1],size[2],size[3],size[4])
    if k then Wall[name](k,dice) end
    return k~=nil
end

local function entered(places)
    for _,d in ipairs(places.level.plan.doors) do
        if d.style=="flat" and d.wall and (d.wall.a==places.space or d.wall.b==places.space) then return true end
    end
    return false
end

-- Coats and keys only hang where people come home.
function Hung.room(places,class,dice)
    local home = places.space.kind~="hall" or entered(places)
    for _,group in ipairs((rooms[places.space.kind] or {})[class] or {}) do
        local name = dice:pick(group)
        if home or name~="coats" and name~="keyboard" then Hung.one(places,dice,name) end
    end
end

-- A switch beside the handle of every door and a few sockets above the skirting.
function Hung.electric(places,class,dice)
    local worn,room = class=="arm" or class=="slum",places.room
    for _,side in ipairs(room.sides) do
        for _,span in ipairs(side.taken) do
            if not span.open then
                local k = places:wall(side,span.high+0.15,0.045,1,1.16,0.02) or places:wall(side,span.low-0.15,0.045,1,1.16,0.02)
                if k then Wall.switch(k,worn) end
            end
        end
    end
    for _=1,2 do
        local k = places:hang(dice,0.05,0.2,0.4,0.02)
        if k then Wall.socket(k,worn) end
    end
end

return Hung
