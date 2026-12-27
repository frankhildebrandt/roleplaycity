-- A mesh may belong to both the displayed and the next view while streaming.
return function(meshes, current, nextView)
    if not meshes then return end
    for key, entry in pairs(meshes) do
        if entry.mesh and not (current and current[key] == entry) and not (nextView and nextView[key] == entry) then
            entry.mesh:release()
        end
    end
end
