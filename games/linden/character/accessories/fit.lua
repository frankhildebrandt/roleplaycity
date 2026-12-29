local Fit = {}

-- Give each measurement its own byte so two-digit cuts never alias a neighbouring sleeve.
function Fit.key(look, ...)
    return string.char(look.body, look.build or 5, look.fitness or 4, ...)
end

local function adjust(section, delta, weight)
    if not delta or weight == 0 then return end
    for i, radius in ipairs(section) do section[i] = radius + delta[i] * math.abs(weight) end
end

-- Blend measured offsets with the same signed weights as the skinned garment.
function Fit.section(look, base, delta)
    local build, fitness = ((look.build or 5) - 5) / 4, ((look.fitness or 4) - 4) / 3
    local section = {unpack(base)}
    adjust(section, delta[build < 0 and "slim" or "broad"], build)
    adjust(section, delta[fitness < 0 and "soft" or "toned"], fitness)
    return section
end

return Fit
