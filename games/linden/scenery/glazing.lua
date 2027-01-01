local glazing = require("games.linden.scenery.materials").glazing

-- Coat the street side of a clear pane. Only the face towards local +Z exists, so the view out of the room stays clear.
-- The coat lies in front of a pane with this centre, size and thickness.
return function(k,x,y,z,w,h,thick)
    local l,r,b,t,front = x-w/2,x+w/2,y-h/2,y+h/2,z+(thick or 0.012)/2+0.002
    k:tri(l,b,front,r,b,front,r,t,front,glazing)
    k:tri(l,b,front,r,t,front,l,t,front,glazing)
end
