local Pose = {}
local fingers = {"index", "middle", "ring", "pinky"}

function Pose.ease(t, start, finish)
    if t <= start then return 0 end
    if t >= finish then return 1 end
    local u = (t - start) / (finish - start)
    return u * u * (3 - 2 * u)
end

function Pose.pulse(t, start, peak, release, finish)
    return Pose.ease(t, start, peak) * (1 - Pose.ease(t, release, finish))
end

-- Mirror the fitted right arm in its parent frames. Pitch is shared by both arms.
function Pose.arm(pose, side, sign, angles, shoulder, elbow, wrist)
    pose:turn("upperarm_" .. side, shoulder * angles[1], sign * shoulder * angles[2], sign * shoulder * angles[3])
    pose:turn("lowerarm_" .. side, elbow * angles[4], sign * elbow * angles[5], sign * elbow * angles[6])
    pose:turn("hand_" .. side, wrist * angles[7], sign * wrist * angles[8], sign * wrist * angles[9])
end

-- Add pressure along the knuckle axes of the relaxed hand. Negative values open the fingers.
function Pose.grasp(pose, side, sign, curl, thumb)
    for i, finger in ipairs(fingers) do
        local amount = curl * (0.78 + 0.085 * i)
        pose:turn(finger .. "_01_" .. side, -0.29 * amount, sign * 0.35 * amount, -sign * 0.59 * amount)
        pose:turn(finger .. "_02_" .. side, -0.39 * amount, sign * 0.47 * amount, -sign * 0.79 * amount)
        pose:turn(finger .. "_03_" .. side, -0.22 * amount, sign * 0.27 * amount, -sign * 0.45 * amount)
    end
    pose:turn("thumb_01_" .. side, -0.24 * thumb, -sign * 0.27 * thumb, sign * 0.08 * thumb)
    pose:turn("thumb_02_" .. side, -0.31 * thumb, sign * 0.16 * thumb, 0)
    pose:turn("thumb_03_" .. side, -0.34 * thumb, 0, 0)
end

-- Temporarily redirect attention from nearby speakers without changing the expression controller.
function Pose.focus(pose, face, amount, pitch, yaw, roll)
    local turn = (yaw - face.yaw) * amount
    pose:turn("neck_01", 0.22 * pitch * amount, 0.27 * turn, 0.4 * roll * amount)
    pose:turn("head", (0.42 * pitch - face.pitch) * amount, 0.43 * turn, 0.6 * roll * amount)
    local x = (0.36 * pitch - face.eyePitch) * amount
    local y = (0.30 * yaw - face.eyeYaw - 0.30 * face.yaw) * amount
    pose:turn("eye_l", x, y - 0.045 * amount, 0)
    pose:turn("eye_r", x, y + 0.045 * amount, 0)
end

return Pose
