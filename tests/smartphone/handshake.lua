-- Confirm only the ticket received by the second device. Neither client knows the other's number yet.
return function(fixture, a, b)
    fixture:send(a, "offer " .. b.id)
    local invite = assert(fixture.inbox[b.id].invite)
    assert(invite.number ~= a.number and invite.name == a.characterName)
    fixture:send(b, "agree " .. invite.number)
    assert(a.contacts[b.number] == b and b.contacts[a.number] == a)
end
