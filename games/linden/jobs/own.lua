-- The job of this client's figure, as the inbox received it.
local Own = {}

function Own.may(view, right)
    local job = view.inbox and view.inbox.job
    return job ~= nil and view.me ~= nil and view.me.state.duty ~= nil and job.rights[right] == true
end

-- The station this figure works for right now, or 0 for a job without one.
function Own.base(view)
    local job = view.inbox and view.inbox.job
    return job and view.me and view.me.state.duty and job.base or nil
end

return Own
