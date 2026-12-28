local Pace = {walk = 1.55, run = 5.8}

-- Allow the measured path length at 60 Hz plus a turn, acceleration and an automatic door.
function Pace.ticks(dx, dz, run)
    return math.ceil(60 * math.sqrt(dx*dx + dz*dz) / (run and Pace.run or Pace.walk)) + 105
end

return Pace
