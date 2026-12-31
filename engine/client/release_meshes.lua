-- A mesh may belong to both the displayed and the next view while streaming.
return function(meshes, current, nextView, cache)
    if not meshes then return end
    for key, entry in pairs(meshes) do
        if entry.mesh and not (current and current[key] == entry) and not (nextView and nextView[key] == entry) then
            if cache and not entry.stale then cache:keep(entry) else entry.mesh:release() end
        end
    end
end
