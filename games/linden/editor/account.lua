local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")
local Register = require("games.linden.editor.register")
local Terms = require("games.linden.editor.terms")
local Consent = require("games.linden.character.consent")
local Account = {}

-- Each of these brings the figure the player goes on with.
local finished = {saved = true, reset = true, guest = true, returned = true}

local reasons = {
    busy = "Bitte kurz warten und erneut speichern.",
    invalid = "Bitte Name und Alter prüfen.",
    denied = "Änderung an diesem Ort nicht möglich.",
    error = "Speichern fehlgeschlagen. Bitte erneut versuchen.",
}

function Account.begin(editor, reset)
    local code = reset and Look.encode(Identity.generate(math.random)) or editor.desired or editor.profile.code
    editor:prepare(code)
    editor.mode = reset and "reset" or "start"
    editor:hang()
    editor:replace(editor.draft)
    editor.form = Register.new(editor)
end

-- Show the rules in front of the figure, before its registration or its first step.
function Account.ask(editor)
    editor:prepare(editor.profile.code)
    editor.mode, editor.form = "terms", Terms.new(editor)
end

function Account.agree(editor)
    editor.request, editor.pending, editor.error = "agree " .. Consent.version, true, nil
end

-- Leave the registration for another figure of the same account.
function Account.back(editor)
    editor.request = "app figure back"
end

function Account.confirm(editor)
    if editor.profile and editor.profile.reset then
        editor.form = Register.new(editor, true)
        editor.preview.zoom = 0
    end
end

function Account.submit(editor)
    local code = Look.encode(editor.draft)
    if editor.registration then
        local form = editor.registration
        editor.request = ("%s %s %s %s"):format(editor.mode, form.age, code, form.name)
    else
        editor.request = "ch:" .. code
    end
    editor.pending, editor.error = true, nil
end

-- Submit reliable edits once. Only an authoritative answer may close a managed editor.
function Account.sync(editor, session, me)
    local profile = session.profile
    if not profile then return end
    if editor.profile ~= profile then
        editor.profile = profile
        if profile.status == "ready" then
            if not me then editor.profile = nil return end
            editor:finish()
            if profile.consentDue then Account.ask(editor)
            elseif not profile.created then Account.begin(editor, false) end
        elseif profile.status == "agreed" or profile.status == "figure" then
            editor:finish()
            if not profile.created then Account.begin(editor, false) end
        elseif profile.status == "departed" then
            editor:finish()
            Account.begin(editor, false)
        elseif finished[profile.status] then
            editor:finish()
        elseif profile.status == "permission" then
            if not profile.reset and (editor.mode == "reset" or editor.form and editor.form.confirm) then
                editor:finish()
            end
        elseif editor.pending then
            editor.pending = false
            editor.error = reasons[profile.status] or reasons.error
        end
    end
    if editor.request then
        session:action(editor.request)
        editor.request = nil
    end
end

return Account
