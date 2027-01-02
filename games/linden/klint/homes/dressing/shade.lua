-- Move a colour without touching its material.
return function(color,amount)
    local result,place = color-color%0x1000000,1
    for _=1,3 do
        local part = math.floor(color/place)%256
        result = result+math.max(0,math.min(255,math.floor(part*(1+amount))))*place
        place = place*256
    end
    return result
end
