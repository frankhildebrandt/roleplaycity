-- Local access lane at the lake. Change the timing during motion and reload without losing its position.
return function(site, state)
    state.height = state.height or 1
    if site.event == "use" then state.open = not state.open end
    if site.event == "storm" then state.storm = site.value ~= "off" end
    if state.storm then site.sky(17.5, {clouds=1, rain=0.85, fog=0.3}) end
    local open = state.open or state.height < 0.1 and site.distance < 1.5
    local step = site.dt / 1.25
    state.height = math.min(1, math.max(0, state.height + (open and -step or step)))
    local h = state.height^2 * (3 - 2*state.height)
    for i = -1, 1 do
        site.prop("poller" .. i, "baudi_hof_poller", {x=i*0.76, lift=(h-1)*0.98, ground=true})
    end
    site.prompt(state.open and "Durchfahrt schließen" or "Durchfahrt öffnen", 5)
end
