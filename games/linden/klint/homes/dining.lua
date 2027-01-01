local Rooms = require("games.linden.placements.eigenheim.rooms")

-- A long table for six with flowers. Along turns it from X to Z.
return function(place,u,z,along)
    place("eigenheim_tafel",u,z,along and 90 or 0)
    for i=-1,1 do
        for side=-1,1,2 do
            local a,c = 0.84*i,side*0.99
            local x,y,yaw = u+a,z+c,side==1 and 180 or 0
            if along then x,y,yaw = u+c,z+a,side==1 and -90 or 90 end
            place("restaurant_stuhl",x,y,yaw)
        end
    end
    Rooms.flowers(place,u,z,0.766)
end
