-- The jobs of this client's figure, as the inbox received them.
local Own = {}

-- The first of the jobs that passes a test, or the one with this number.
function Own.find(inbox, test)
    if not inbox or not inbox.job then return end
    for _, job in ipairs({inbox.job, unpack(inbox.others or {})}) do
        if job.id == test or type(test) == "function" and test(job) then return job end
    end
end

-- Whether the figure is on duty. Everybody sees a uniform, a shift in plain clothes is only known to its owner.
function Own.working(view)
    local job = view.inbox and view.inbox.job
    return view.me ~= nil and (view.me.state.duty ~= nil or job ~= nil and job.duty == true)
end

function Own.may(view, right)
    local job = view.inbox and view.inbox.job
    return job ~= nil and Own.working(view) and job.rights[right] == true
end

-- The station this figure works for right now, or 0 for a job without one.
function Own.base(view)
    local job = view.inbox and view.inbox.job
    return job and Own.working(view) and job.base or nil
end

-- The same number as Rank:desk on the server.
function Own.desk(view)
    local base = Own.base(view)
    return base and (base > 0 and base or view.inbox.job.id) or nil
end

return Own
