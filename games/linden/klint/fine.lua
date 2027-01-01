-- On the highest level the skyline keeps every window of the near houses, so nothing changes on the way there.
-- The shared entry of the house stays as it is for the other levels.
return function(cell,b)
    return cell.fine and setmetatable({fine=true},{__index=b}) or b
end
