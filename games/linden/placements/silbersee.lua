-- Edit the group origin once to move the visitor centre and all its furniture together.
return function(world)
    local site = world:group({x = 1303, z = -2414})
    site:place("seehaus", {})
    site:place("bank", {x = -5, z = 9, yaw = 15})
    site:place("bank", {x = 12, z = 7, yaw = 90})
    site:row("stuhl", {x = 5, z = 10, count = 3, dx = 1.25, yaw = 12})
    site:row("kiefer", {x = -13, z = -10, count = 4, dz = 7})
    site:place("kiefer", {x = 12, z = -7, scale = 1.25, yaw = 127})
    site:place("kiefer", {x = 15, z = -1, scale = 0.81, yaw = 32})
end
