local abs, min = math.abs, math.min

-- A zero tangent at an extremum keeps the doors flat and prevents overshoot at the wings.
local function slope(rows, i, column)
    local a, b, c = rows[i-1], rows[i], rows[i+1]
    if not (a and c and a[column] and c[column]) then return 0 end
    local left = (b[column]-a[column])/(b[1]-a[1])
    local right = (c[column]-b[column])/(c[1]-b[1])
    if left*right <= 0 then return 0 end
    if i == 2 or i == #rows-1 then
        local endSlope = i == 2 and left or right
        return (left < 0 and -1 or 1)*min(abs(left), abs(right), 0.62*abs(endSlope))
    end
    return 2*left*right/(left+right)
end

-- The two end curves start tangent to the number plate plane.
local function blend(rows, i, t)
    local a, b = rows[i], rows[i+1]
    local dz, u = b[1]-a[1], 1-t
    local position = i == 1 and t*t or i == #rows-1 and 1-u*u or t
    local row = {a[1]+dz*position}
    for k = 2, min(#a, #b) do
        local dy = b[k]-a[k]
        local m, n = slope(rows,i,k)*dz, slope(rows,i+1,k)*dz
        if i == 1 then
            row[k] = b[k]-dy*u*u-2*n*t*u
        elseif i == #rows-1 then
            row[k] = a[k]+dy*t*t+2*m*t*u
        else
            row[k] = a[k]+dy*t*t*(1+2*u)+t*u*(m*u-n*t)
        end
    end
    return row
end

-- The wing and the wheel opening share vertices, with extra samples at the ends of the arc.
local function profiles(model, level)
    local keys, rows = model.sections, {index = {}}
    for i = 1, #keys-1 do
        local a, b = keys[i], keys[i+1]
        local wheel = a.well or b.well
        local count = level == 0 and 3 or 1
        if wheel then count = level == 0 and 5 or 3
        elseif i == 1 or i == #keys-1 then count = level == 0 and 6 or 3
        elseif b[1]-a[1] < 0.18 and abs(b[5]-a[5]) < 0.04 then count = 1 end
        rows.index[i] = #rows+1
        for j = 0, count-1 do
            local t = j/count
            if b.well then t = 1-math.cos(t*math.pi/2)
            elseif a.well then t = math.sin(t*math.pi/2) end
            rows[#rows+1] = j == 0 and a or blend(keys,i,t)
        end
    end
    rows.index[#keys] = #rows+1
    rows[#rows+1] = keys[#keys]
    return rows
end

return function(model, level)
    model.profiles = model.profiles or {}
    if not model.profiles[level] then model.profiles[level] = profiles(model, level) end
    return model.profiles[level]
end
