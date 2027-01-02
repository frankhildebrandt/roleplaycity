local Grants = {}
Grants.__index = Grants
local results = {granted = true, refused = true, denied = true, offline = true}

function Grants.new(pipe)
    return setmetatable({pipe = pipe}, Grants)
end

-- Name the accounts of both players to the gateway. Only one request is open at a time, and nothing waits for the answer.
function Grants:request(officer, guest, done)
    if self.job then return false, "busy" end
    if not self.pipe or not self.pipe:begin(officer.account .. " " .. guest.account) then return false, "offline" end
    self.job = {done = done, expires = clock.now() + 14}
    return true
end

function Grants:update(now)
    local job = self.job
    if not job then return end
    local status = now >= job.expires and "offline" or self.pipe:poll()
    if status == "" then return end
    self.pipe:reset()
    self.job = nil
    job.done(results[status] and status or "offline")
end

return Grants
