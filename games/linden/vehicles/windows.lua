local Windows = {roofTravel = 3}
local travel = 0.52

local function lowered(mask, index)
    return math.floor(mask / 2^(index-1)) % 2
end

-- Only the occupant at a side window has its switch. The window stays with the vehicle.
function Windows.toggle(fleet, player)
    local car = fleet:riding(player)
    local index = car and car.spec.seats[player.state.seat].window
    if not index then return false end
    local mask = car.windows + (1-2*lowered(car.windows, index))*2^(index-1)
    Windows.set(fleet, car, mask)
    return true
end

function Windows.drop(car, index)
    return car.panes and car.panes[index] or lowered(car.windows or 0, index)
end

-- A new observer sees the final position. A reversal continues from the current height.
function Windows.set(receiver, car, mask, initial)
    if initial then
        receiver.panes[car], car.panes = nil, nil
    elseif mask ~= car.windows and not car.panes then
        local panes = {}
        for i = 1, car.spec.windows do panes[i] = lowered(car.windows, i) end
        receiver.panes[car], car.panes = true, panes
    end
    car.windows = mask
end

-- The server uses the same travel as the renderer so a half-open pane also sounds half-open.
function Windows.update(receiver, dt)
    for car in pairs(receiver.roofs) do
        local delta = dt/Windows.roofTravel
        car.roof = car.open and math.min(1, car.roof + delta) or math.max(0, car.roof - delta)
        if car.roof == (car.open and 1 or 0) then receiver.roofs[car] = nil end
    end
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
    if car.spec.cycle or car.roof == 1 then return 1 end
    local sealed = 0.12
    local best = sealed + (1-sealed)*car.roof
    if car.windows == 0 and not car.panes then return best end
    local seat = car.spec.seats[index]
    local side = (outside.x-car.x)*math.cos(car.yaw) - (outside.z-car.z)*math.sin(car.yaw)
    for i = 1, car.spec.windows do
        local drop = Windows.drop(car, i)
        if drop > 0 then
            local pane = car.spec.seats[i]
            local gap = (seat.x-pane.x)^2 + (seat.z-pane.z)^2
            local gain = side*pane.x > 0 and 0.96 or 0.52
            best = math.max(best, sealed + drop*(gain/(1+0.65*gap)-sealed))
        end
    end
    return best
end

return Windows
