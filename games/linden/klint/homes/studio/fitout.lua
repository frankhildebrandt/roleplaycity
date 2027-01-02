local Ascent = require("games.linden.klint.homes.studio.ascent")
local Frame = require("games.linden.scenery.city.frame")
local Pen = require("games.linden.klint.homes.studio.pen")
-- Brings the arrangements of a studio house to both readers, see pen.lua. A space names its scene.
return function(scenes)
    local Fitout = {}

    function Fitout.decor(level,objects,space)
        local scene = scenes[space.scene]
        if not scene then return false end
        scene(Pen.furnishing(level,objects,space),space)
        return true
    end

    function Fitout.draw(mesh,level,pause)
        for _,space in ipairs(level.plan.spaces) do
            local scene = scenes[space.scene]
            if scene then
                scene(Pen.drawing(mesh,level,space),space)
                pause()
            end
        end
        if level.building.ascent then Ascent.rails(Frame.new(mesh,{x=0,z=0},{x=0,y=0,z=0,yaw=0},0),level) end
    end

    return Fitout
end
