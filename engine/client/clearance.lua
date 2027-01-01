-- Return the room a lens needs so that even the corners of its 12 cm near plane stay in front of a wall.
return function(fov, aspect)
    local span = math.tan(math.rad(fov) * 0.5)
    return 0.12 * math.sqrt(1 + span * span * (1 + math.max(aspect or 0, 16 / 9)^2))
end
