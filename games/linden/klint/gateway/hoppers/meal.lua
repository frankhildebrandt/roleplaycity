local M = require("games.linden.scenery.materials")
local Meal = {}
local red,cream,bun = 0xc62f2a,0xfbeed2,0xd99442

-- Scale a frame, so that the same dish fits on a tray and on a board.
local function scaled(k,factor)
    local big = setmetatable({},getmetatable(k))
    for key,value in pairs(k) do big[key] = value end
    local function by(name,lengths)
        local draw = k[name]
        big[name] = function(_,...)
            local args = {...}
            for _,i in ipairs(lengths) do args[i] = args[i] and args[i]*factor end
            return draw(k,unpack(args,1,select("#",...)))
        end
    end
    by("box",{1,2,3,4,5,6})
    by("post",{1,2,3,4,5,7})
    by("ball",{1,2,3,4,6})
    by("rod",{1,2,3,4,5,6,7})
    by("bevel",{1,2,3,4,5,6,8,9})
    return big
end

function Meal.burger(k)
    k:post(0,0,0,0.052,0.024,bun,0.056,14)
    k:post(0,0.024,0,0.06,0.009,0x7ea63d,0.062,11)
    k:post(0,0.033,0,0.056,0.018,0x5a2c1d,0.056,14)
    k:box(0,0.053,0,0.098,0.004,0.098,0xf3b637,38)
    k:ball(0,0.058,0,0.056,bun,0.043)
end

function Meal.fries(k)
    k:bevel(0,0.045,0,0.085,0.09,0.045,red,0.012,0.006)
    for i=0,8 do
        local x = (i-4)*0.0085
        k:box(x,0.098+(i*5%4)*0.006,(i%3-1)*0.011,0.0085,0.06,0.0085,0xf1c653,i*17)
    end
end

function Meal.cup(k)
    k:post(0,0,0,0.031,0.12,cream,0.041,14)
    k:post(0,0.036,0,0.0365,0.03,red,0.0385,14)
    k:post(0,0.12,0,0.044,0.008,M.lacquer+0xf2efe6,0.042,14)
    k:rod(0.008,0.12,0,0.02,0.19,0.006,0.0035,red,6)
end

-- One guest's order on a red tray.
function Meal.tray(k)
    k:bevel(0,0.009,0,0.43,0.018,0.31,M.lacquer+0xa92a25,0.03,0.008)
    k:box(0,0.019,0,0.37,0.002,0.25,cream)
    Meal.burger(k:at(-0.09,0.02,0.03,20))
    Meal.fries(k:at(0.07,0.02,0.05,-16))
    Meal.cup(k:at(0.13,0.02,-0.07))
end

function Meal.large(k,dish) Meal[dish](scaled(k,dish=="burger" and 3 or 2.6)) end

return Meal
