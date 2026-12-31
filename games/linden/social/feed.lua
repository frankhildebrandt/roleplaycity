-- The reader's copy of the public boards. The server sends a whole board when its app opens and changes afterwards.
local Text = require("games.linden.social.text")
local Feed = {}

function Feed.new()
    return {news = {list = {}, byID = {}}, ads = {list = {}, byID = {}}}
end

local function read(line)
    local id, age, mine, liked, count, number, name, text =
        line:match("^(%d+) (%d+) ([01]) ([01]) (%d+) ([%d%-]+) ([^\t]+)\t(.+)$")
    if not id or #name > 64 or not Text.valid(name) or not Text.valid(text) then return end
    return {id = tonumber(id), at = clock.now() - tonumber(age), mine = mine == "1", liked = liked == "1",
            count = tonumber(count), number = number ~= "-" and number or nil, name = name, text = text}
end

-- New posts arrive with rising numbers. The newest comes first.
local function put(board, post)
    local known = board.byID[post.id]
    if known then
        for name, value in pairs(post) do known[name] = value end
        return
    end
    board.byID[post.id] = post
    local at = 1
    while board.list[at] and board.list[at].id > post.id do at = at + 1 end
    table.insert(board.list, at, post)
end

local actions = {}

function actions.open(inbox, name)
    if not inbox.boards[name] then return end
    inbox.boards[name] = {list = {}, byID = {}, ready = true}
end

function actions.posts(inbox, detail)
    local name, lines = detail:match("^(%a+)\n(.+)$")
    local board = inbox.boards[name]
    if not board then return end
    for line in lines:gmatch("[^\n]+") do
        local post = read(line)
        if post then put(board, post) end
    end
end

function actions.drop(inbox, id)
    id = tonumber(id)
    for _, board in pairs(inbox.boards) do
        for i, post in ipairs(board.list) do
            if post.id == id then
                table.remove(board.list, i)
                board.byID[id] = nil
                break
            end
        end
    end
end

function actions.written(inbox, name)
    local board = inbox.boards[name]
    if board then board.pending, board.writing = nil, nil end
end

function actions.new(inbox, name)
    local board = inbox.boards[name]
    if board then board.fresh = true end
end

function Feed.receive(inbox, data)
    local action, detail = data:match("^(%a+) ?(.*)$")
    if actions[action] then actions[action](inbox, detail) end
end

return Feed
