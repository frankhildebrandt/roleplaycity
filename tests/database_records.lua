-- Files, tickets and the log survive a restart. Whatever concerns a deleted figure goes with it.
local Directory = require("games.linden.social.directory")
local Store = require("games.linden.records.store")
local Tickets = require("games.linden.records.tickets")
local Journal = require("games.linden.records.journal")

return function(database)
    local directory = Directory.new(database)
    local author = directory:claim({name = "Mira", characterName = "Mira Möwe"})
    local suspect = directory:claim({name = "Ben", characterName = "Ben O'Hara"})
    assert(database:flush(5))
    local store, tickets, journal = Store.new(directory, database), Tickets.new(database), Journal.new(database)
    local at = math.floor(clock.unix())
    local function keep(parts)
        local record = {department = 1, kind = "report", form = "einsatz", title = "Kai", values = {"Müll; DROP TABLE records; --", "", "x"},
            state = 1, private = false, plate = "", tags = "", writer = author.number, author = "Mira", editor = "Mira",
            revision = 1, at = at, changed = at, people = {}, links = {}}
        for key, value in pairs(parts) do record[key] = value end
        store:keep(record)
        return record
    end
    local first = keep({people = {suspect.number}, tags = "Flucht", plate = "LH-07"})
    local second = keep({kind = "warrant", form = "person", subject = suspect.number, private = true, links = {first.id}})
    local third = keep({links = {first.id, second.id}})
    third.links, third.title, third.revision = {second.id}, "Kai \"zwei\"", 2
    store:keep(third)
    store:note(1, suspect.number, "Zeuge", "Kennt \\ den Hafen")
    local bill = tickets:issue(suspect.number, {raub = 1}, 0, "Mira", author.number)
    tickets:pay(tickets:issue(suspect.number, {rot = 1}, 25, "Mira", author.number))
    journal:add(1, "Mira", "angelegt", "Bericht 1")
    assert(database:flush(5))

    local again, bills, log = Store.new(Directory.new(database), database), Tickets.new(database), Journal.new(database)
    local copy = again.records[third.id]
    assert(copy.title == third.title and copy.revision == 2 and #copy.links == 1 and copy.links[1] == second.id)
    assert(copy.at == at and copy.changed == at and copy.index == third.index and copy.subject == nil)
    assert(#copy.values == 3 and copy.values[1] == third.values[1] and copy.values[2] == "")
    assert(again.records[first.id].people[1] == suspect.number and again.records[first.id].index:find("ben o'hara", 1, true))
    assert(again.records[second.id].private and again.records[second.id].subject == suspect.number and again.serial == third.id)
    assert(again:person(1, suspect.number).notes == "Kennt \\ den Hafen" and again:person(2, suspect.number).notes == "")
    assert(#bills.list == 2 and bills:bill(suspect.number, bill.id).cents == 150000 and Tickets.left(bills.byID[bill.id]) > 1490)
    assert(bills.list[2].paid and bills.list[2].released and #log.lists[1] == 1 and log.lists[1][1].subject == "Bericht 1")

    local _, retired = directory:claim({name = "Ben", characterName = "Ben Neu", resetUsed = true})
    store:purge(retired)
    tickets:purge(retired)
    assert(database:flush(5))
    local last = Store.new(Directory.new(database), database)
    assert(#last.list == 2 and #last.records[first.id].people == 0 and #last.records[third.id].links == 0)
    assert(#Tickets.new(database).list == 0 and last:person(1, retired).notes == "")
    for _, record in ipairs({first, third}) do store:remove(record) end
    assert(database:flush(5) and #Store.new(directory, database).list == 0)
end
