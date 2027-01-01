local Limb = require("games.linden.character.animation.limb")
local Goal = {}

-- Where the end of a limb belongs, written for the right side as
--   x, y, z       to the right, up from the floor or the mattress, and back, in metres
--   joint         measure the place from this joint in the bind pose instead, along with aim and face
--   aim, face     where toes or fingers point, and where sole or palm faces
--   bend          where the knee or the elbow points
-- "side" is -1 for the left limb, which mirrors everything. Write position, aim, face and bend to "out", in the
-- space of the figure, whose root stands at "origin".
function Goal.place(goal, side, origin, frame, pose, out)
    local aim, face, bend = goal.aim, goal.face, goal.bend
    local ax, ay, az = Limb.unit(aim[1], aim[2], aim[3])
    local nx, ny, nz = Limb.across(face[1], face[2], face[3], ax, ay, az)
    ax, nx = side * ax, side * nx
    if goal.joint then
        frame:read(pose, side < 0 and goal.mirror or goal.joint)
        out[1], out[2], out[3] = frame:point(side * goal.x, goal.y, goal.z)
        out[4], out[5], out[6] = frame:turn(ax, ay, az)
        out[7], out[8], out[9] = frame:turn(nx, ny, nz)
    else
        out[1], out[2], out[3] = side * goal.x - origin.x, goal.y - origin.y, goal.z - origin.z
        out[4], out[5], out[6], out[7], out[8], out[9] = ax, ay, az, nx, ny, nz
    end
    out[10], out[11], out[12] = side * bend[1], bend[2], bend[3]
end

return Goal
