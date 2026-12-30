-- Write a current record the way an older release stored it, with its list of unlocked cuts and colours.
local unlocked = "8101010181110101090c0909030509050303050901030901030509"

return function(data, version)
    local cleared, economy, ink, duty, reset, look, rest = data:match(
        "^linden7 (%d) (%S+) (%S+) (%d %d+) (%d) (%S+) (%d %d\n[^\n]+\n[^\n]+\n[^\n]+\n)")
    local head = {reset}
    if version == 1 then head = {} end
    if version >= 3 then table.insert(head, 1, duty) end
    if version >= 4 then table.insert(head, 1, ink) end
    if version >= 5 then table.insert(head, 1, economy) end
    if version >= 6 then table.insert(head, 1, cleared) end
    head[#head + 1] = look
    return ("linden%d %s %s %s"):format(version, table.concat(head, " "), unlocked, rest)
end
