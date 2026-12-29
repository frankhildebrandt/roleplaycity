-- Preview the passenger route in daylight or at a specific hour without changing the map.
return function(site, state)
    if site.event == "hour" then state.hour = assert(tonumber(site.value), "Uhrzeit prüfen") end
    site.sky(state.hour or 16.5)
end
