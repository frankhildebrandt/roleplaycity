local Schema = require("games.linden.social.schema")
-- All steps of the database before this one, as a previous server runs them on a newer database.
return function(own)
    for i, sql in ipairs(Schema) do
        if sql == own then return {unpack(Schema, 1, i - 1)} end
    end
end
