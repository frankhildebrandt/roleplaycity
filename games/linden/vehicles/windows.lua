local Windows = {}
local travel = 0.52

local function lowered(mask, index)
    return math.floor(mask / 2^(index-1)) % 2
end

-- Only the occupant at a side window has its switch. The window stays with the vehicle.
function Windows.toggle(fleet, player)
    local car = fleet:riding(player)
    local index = car and car.spec.seats[player.state.seat].window
    if not index then return false end
    car.windows = car.windows + (1-2*lowered(car.windows, index))*2^(index-1)
    return true
end

function Windows.drop(car, index)
    return car.panes and car.panes[index] or lowered(car.windows or 0, index)
end

-- A new observer sees the final position. A reversal continues from the current height.
function Windows.receive(receiver, car, mask, initial)
    if initial then
        receiver.panes[car], car.panes = nil, nil
    elseif mask ~= car.windows and not car.panes then
        local panes = {}
        for i = 1, car.spec.windows do panes[i] = lowered(car.windows, i) end
        receiver.panes[car], car.panes = true, panes
    end
    car.windows = mask
end

function Windows.update(receiver, dt)
    for car in pairs(receiver.panes) do
        local moving = false
        for i, current in ipairs(car.panes) do
            local target = lowered(car.windows, i)
            local nextHeight = math.max(current-dt/travel, math.min(target, current+dt/travel))
            car.panes[i] = nextHeight
            if nextHeight ~= target then moving = true end
        end
        if not moving then receiver.panes[car], car.panes = nil, nil end
    end
end

-- An opening on the far side or in another row transmits less sound than the one beside you.
function Windows.gain(car, index, outside)
    if car.spec.cycle or car.open then return 1 end
    if car.windows == 0 then return 0.12 end
    local seat = car.spec.seats[index]
    local side = (outside.x-car.x)*math.cos(car.yaw) - (outside.z-car.z)*math.sin(car.yaw)
    local best = 0.12
    for i = 1, car.spec.windows do
        if lowered(car.windows, i) == 1 then
            local pane = car.spec.seats[i]
            local gap = (seat.x-pane.x)^2 + (seat.z-pane.z)^2
            local gain = side*pane.x > 0 and 0.96 or 0.52
            best = math.max(best, gain/(1+0.65*gap))
        end
    end
    return best
end

return Windows
