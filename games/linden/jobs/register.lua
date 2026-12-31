-- Every change to a job and its people. The names stay as they were at that moment.
return require("games.linden.records.chronicle").extend({
    table = "job_log", most = 10000, size = 50, numbers = {job = true},
    columns = {"name", "account", "job", "place", "figure", "subject", "before", "after"},
})
