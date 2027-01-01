local kilobyte, measuring = 1024, "wird gemessen"

local function volume(rates)
    return ("Up %.1f · Down %.1f KB/s · %.0f / %.0f Pakete/s"):format(
        rates.up / kilobyte, rates.down / kilobyte, rates.packetsUp, rates.packetsDown)
end

-- Everybody else in the latest snapshot. Snapshots never contain players out of range.
local function others(view)
    local count = 0
    for id in pairs(view.players) do
        if id ~= view.me.id then count = count + 1 end
    end
    return count
end

-- Rows about the connection to the server. Without a session there are none, and a client from before the transport
-- counters shows only the players.
return function(view)
    local traffic, rows = view.traffic, {}
    if not traffic then return rows end
    local rates = traffic.rates
    if traffic.host.traffic then
        rows[1] = {"Netzwerk", rates and volume(rates) or measuring}
        rows[2] = {"Ping", traffic.ping and ("%d ms · Schwankung %d ms"):format(traffic.ping, traffic.jitter) or measuring}
    end
    local stream = ("%d andere · %d online"):format(others(view), view.online)
    if rates then stream = stream .. (" · %.0f Snapshots/s"):format(rates.snapshots) end
    rows[#rows+1] = {"Spieler", stream}
    return rows
end
