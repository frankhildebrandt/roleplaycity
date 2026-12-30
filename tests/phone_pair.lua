local Atlas = require("games.linden.island.atlas")
local meet = "Treffen wir uns im Seehaus?"
local reply = "Ja, ich rufe dich vom Nordkap an."
local heard = "Ich höre dich!"

-- Exchange numbers in person, then prove both directions of a call outside visibility.
return function(pair, me, other, elapsed, received)
    local client, state = pair.client, pair.state
    local inbox, hud = client.session.inbox, client.hud
    local first = pair.slot == 1
    local function press(id) hud:press(id, client.style.view(client)) end
    local peer = inbox.order[1]
    local log = peer and peer.history
    if state == "exchange" then
        if first and other and elapsed > 0.4 then
            client:action("phone")
            press("contacts")
            press("near")
            press("offer " .. other.id)
            pair:stage("contacts")
        elseif inbox.invite then
            client:action("phone")
            pair:stage("invitation")
        end
    elseif state == "invitation" and elapsed > 0.6 then
        press("agree " .. inbox.invite.number)
        pair:stage("contacts")
    elseif state == "contacts" and peer and elapsed > 0.35 then
        assert(other and peer.slot == other.id and peer.name == other.name)
        press("thread " .. peer.number)
        if not first then
            peer.draft = meet
            press("send")
            press("pin")
        end
        pair:stage("messages")
    elseif state == "messages" and #log >= (first and 2 or 3) then
        assert(log[1].text == meet and log[1].me ~= first)
        assert(math.abs(log[2].x - 1303) < 3 and math.abs(log[2].z + 2413) < 3)
        if first then
            peer.draft = reply
            press("send")
        else
            assert(log[3].text == reply)
        end
        pair:stage("chat")
    elseif state == "chat" and elapsed > 0.5 and #log == 3 then
        press("mark 2")
        assert(hud.map.pin and Atlas.stops[hud.map.index].id == "see")
        pair:stage("meeting")
    elseif state == "meeting" and elapsed > 0.55 then
        hud:dismiss()
        if first then client:action("travel:kap") end
        pair:stage("separated")
    elseif state == "separated" and not other and elapsed > 0.65 then
        if first then
            assert(me.z < -6500)
            client:action("phone")
            press("thread " .. peer.number)
            press("dial")
            pair:stage("dialling")
        elseif inbox.call then
            assert(inbox.call.state == "incoming")
            pair:stage("ringing")
        end
    elseif state == "ringing" and elapsed > 0.65 then
        client:action("phone")
        assert(hud.app == "call")
        press("pick " .. inbox.call.key)
        pair:stage("dialling")
    elseif state == "dialling" and inbox.line and me.state.device == 3 then
        assert(not other and hud.app == "call")
        pair:stage("phone")
    elseif state == "phone" and received >= 35 and client.voice:playing(0) then
        assert(not other and pair.stats.left == 0 and pair.stats.right > 0)
        pair.direct = received
        if not first then
            client.session:action("app text " .. peer.number .. " " .. heard)
            pair:stage("listening")
        elseif log[4] and log[4].text == heard then
            press("hang " .. inbox.line)
            pair:stage("listening")
        end
    elseif state == "listening" and not inbox.call then
        assert(not inbox.line and log[5].status == "Anruf beendet")
        hud:dismiss()
        pair:stage("hangup")
    elseif state == "hangup" and pair:silent(elapsed) then
        assert(not client.voice:playing(0) and not me.state.device)
        pair:stage("complete")
    end
    return 0, 0
end
