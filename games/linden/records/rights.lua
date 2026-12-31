-- The lowest of the five grades that may do something. Everybody on duty reads the files of the own department, and
-- authors may always change what they wrote.
local Ranks = require("games.linden.duty.ranks")
local Rights = {ticket = 2, release = 2, notice = 3, edit = 3, calls = 3, delete = 4, void = 4, private = 4, log = 4}

function Rights.may(duty, action)
    return Ranks.grade(duty) >= Rights[action]
end

return Rights
