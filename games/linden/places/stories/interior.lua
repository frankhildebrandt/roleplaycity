-- Keep furniture aligned with the shell's doorway, including rotated buildings.
return function(site, model, offset)
    local shell = site:place(model, offset)
    return site.world:group({x = shell.x, z = shell.z, yaw = math.deg(shell.yaw)}), shell
end
