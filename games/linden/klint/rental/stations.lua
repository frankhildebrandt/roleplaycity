local road = require("games.linden.klint.lanes.profile").road

-- A car drives nose first into a rear courtyard. The key receiver is on the driver's left.
local function bay(id,name,streetX,z,side)
    local x = streetX+15*side
    return {
        id=id, name=name, x=x, z=z, yaw=-side*math.pi/2,
        streetX=streetX, terminalX=x, terminalZ=z-2.65*side,
        apron={x=streetX+(19+road)/2*side,z=z,w=19-road,d=6.4,y=0.03},
    }
end

return {
    bay("wharf","Mist Wharf",312,11640,-1),
    bay("central","Klint Central",216,12022,-1),
    bay("crown","Crown Point",408,12311,1),
    bay("slate","Slate Row",-72,11832,-1),
    bay("ashbank","Ashbank",1080,11832,-1),
    bay("spindle","Spindle Yard",888,12024,1),
}
