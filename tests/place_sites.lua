-- Return the requested scenery in map order, with exactly one site per target.
return function(world, targets)
    local byTarget, sites = {}, {}
    for _, site in ipairs(world.objects.places) do
        assert(not byTarget[site.target], "Duplicate site for " .. site.target.id)
        byTarget[site.target] = site
    end
    for i, target in ipairs(targets) do
        sites[i] = assert(byTarget[target], "Missing site for " .. target.id)
    end
    return sites
end
