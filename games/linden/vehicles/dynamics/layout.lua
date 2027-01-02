-- Garage order without the cycles. Share of the weight and of the drive on the front axle, tyre grip against an ordinary
-- road tyre and the downforce areas of the front and rear in square metres.
local function car(weight, drive, grip, front, rear)
    return {weight = weight, drive = drive, grip = grip, front = front or 0, rear = rear or 0}
end

return {
    [1] = car(0.60, 1, 0.94),
    [2] = car(0.61, 1, 0.98),
    [3] = car(0.49, 0, 1.00),
    [4] = car(0.58, 1, 0.96),
    [5] = car(0.50, 0.45, 0.95),
    [6] = car(0.56, 0.3, 0.88),
    [7] = car(0.57, 1, 0.90),
    [8] = car(0.40, 0, 0.74),
    [9] = car(0.37, 0, 0.74),
    [10] = car(0.51, 0, 1.06, 0.02, 0.05),
    [11] = car(0.53, 0, 1.00),
    [16] = car(0.43, 0.3, 1.16, 0.32, 0.55),
    [17] = car(0.45, 0, 0.88),
    [18] = car(0.50, 0, 1.08, 0.06, 0.12),
    [19] = car(0.42, 0, 1.13, 0.12, 0.22),
    [20] = car(0.42, 0, 1.24, 0.55, 0.85),
}
