-- A number never gets a second owner. `connect` opens another connection to the same empty schema.
local Directory = require("games.linden.social.directory")
local Schema = require("games.linden.social.schema")

-- The next numbers that the directory draws.
local function draw(list, call)
    local random = math.random
    math.random = function() return assert(table.remove(list, 1), "Drew more numbers than expected") end
    local result = {pcall(call)}
    math.random = random
    assert(result[1], result[2])
    return unpack(result, 2)
end

return function(connect)
    local database, steps = connect(), {}
    for i, step in ipairs(Schema) do
        if step == require("games.linden.social.numbers.schema") then break end
        steps[i] = step
    end
    assert(#steps > 0 and #steps < #Schema)
    database:migrate(steps)
    -- What a server without this step left behind: numbers that only others still know.
    database:read([[INSERT INTO phones (number, figure) VALUES (100001, 'Ada:0'), (100002, 'Bea:0');
        INSERT INTO contacts VALUES (100001, 100002, 'Bea'), (100001, 200001, 'Weg');
        INSERT INTO calls VALUES (1, 100001, 200002, true, false, 5, now()), (2, 100001, 2, true, false, 5, now());
        INSERT INTO messages VALUES (100001, 1, 200003, true, false, 'text card 200009 x', now()),
            (100001, 2, 100002, true, false, 'card 200004 Nora', now());
        INSERT INTO tickets VALUES (1, 100001, '', 0, 0, '', 200005, now());
        INSERT INTO towed_cars VALUES (1, 1, 'K', 0, 0, 0, 'hof', 'Cem', '', '200006', 0, now()), (2, 1, 'K', 0, 0, 0, 'hof', 'Cem', '', '', 0, now());
        INSERT INTO traces VALUES (1, 'blood', '200007', 0, 0, 0, 1), (2, 'casing', '200010', 0, 0, 0, 1)]])
    database:migrate(Schema)
    local function retired()
        return database:read("SELECT coalesce(string_agg(number::text, ' ' ORDER BY number), '') FROM retired_numbers")[1][1]
    end
    assert(retired() == "200001 200002 200003 200004 200005 200006 200007", retired())

    -- The previous server and a deletion by hand also retire a number.
    database:migrate(steps)
    database:write("DELETE FROM phones WHERE number = $1", 100002)
    assert(database:flush(5) and retired():match("^100002 200001"))

    local ada = {id = 1, name = "Ada", resetUsed = true}
    local directory = Directory.new(database)
    local phone, old = draw({100001, 100002, 200001, 200004, 300001}, function() return directory:claim(ada) end)
    assert(old == "100001" and phone.number == 300001 .. "" and database:flush(5))
    database.link:reset()

    -- The next server run begins with the same draws and still avoids all of them.
    database = connect()
    database:migrate(Schema)
    directory = Directory.new(database)
    phone = draw({100001, 200003, 300001, 300002}, function() return directory:claim({id = 2, name = "Gast"}) end)
    assert(phone.number == "300002" and directory.figures["Ada:1"].number == "300001" and database:flush(5))
    local columns = database:read("SELECT count(*) FROM information_schema.columns WHERE table_name = 'retired_numbers' AND table_schema = current_schema()")
    assert(columns[1][1] == "1", "A retired number belongs to nobody")
    database.link:reset()
end
