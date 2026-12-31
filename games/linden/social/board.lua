-- Public posts: Rooftalk for short news and the classified ads of the Ledger. Only readers who have the app
-- open receive changes. Everybody else learns that there is something new.
local Text = require("games.linden.social.text")
local Board = {page = 8, pause = 20 * 60}
Board.__index = Board

-- An ad shows the number of its author. A piece of news shows the name only.
Board.kinds = {
    news = {most = 200},
    ads = {most = 256, own = 5, seconds = 14 * 24 * 3600, number = true},
}

local function add(self, post)
    self.posts[post.id] = post
    table.insert(self.lists[post.board], post)
    self.serial = math.max(self.serial, post.id)
end

function Board.new(send, database)
    local self = setmetatable({send = send, database = database, posts = {}, serial = 0,
                               lists = {news = {}, ads = {}}, readers = {}}, Board)
    if not database then return self end
    for _, row in ipairs(database:read(
        "SELECT id, board, author, name, body, extract(epoch FROM posted_at) FROM posts ORDER BY id")) do
        add(self, {id = tonumber(row[1]), board = row[2], number = row[3], name = row[4], text = row[5],
                   at = tonumber(row[6]), likes = {}, count = 0})
    end
    for _, row in ipairs(database:read("SELECT post, phone FROM likes")) do
        local post = self.posts[tonumber(row[1])]
        post.likes[row[2]], post.count = true, post.count + 1
    end
    return self
end

local function line(post, player)
    local kind = Board.kinds[post.board]
    return ("%d %d %d %d %d %s %s\t%s"):format(post.id, math.max(0, math.floor(clock.unix() - post.at)),
        post.number == player.number and 1 or 0, post.likes[player.number] and 1 or 0, post.count,
        kind.number and post.number or "-", post.name, post.text)
end

local function tell(self, board, message)
    for player, reading in pairs(self.readers) do
        if reading == board then self.send(player.id, "board " .. message(player)) end
    end
end

local function remove(self, post)
    self.posts[post.id] = nil
    for i, other in ipairs(self.lists[post.board]) do
        if other == post then table.remove(self.lists[post.board], i) break end
    end
    if self.database then self.database:write("DELETE FROM posts WHERE id = $1", post.id) end
    tell(self, post.board, function() return "drop " .. post.id end)
end

-- The oldest posts give way, and ads end after two weeks.
local function prune(self, board)
    local list, kind = self.lists[board], Board.kinds[board]
    while list[1] and (#list > kind.most or kind.seconds and clock.unix() - list[1].at > kind.seconds) do
        remove(self, list[1])
    end
end

-- Send the whole board, then keep this reader up to date until the phone is put away.
function Board:open(player, board)
    if not Board.kinds[board] then return end
    prune(self, board)
    self.readers[player] = board
    self.send(player.id, "board open " .. board)
    local list = self.lists[board]
    for first = 1, #list, Board.page do
        local lines = {}
        for i = first, math.min(#list, first + Board.page - 1) do lines[#lines + 1] = line(list[i], player) end
        self.send(player.id, "board posts " .. board .. "\n" .. table.concat(lines, "\n"))
    end
end

function Board:close(player)
    self.readers[player] = nil
end

local function owned(self, board, number)
    local count = 0
    for _, post in ipairs(self.lists[board]) do
        if post.number == number then count = count + 1 end
    end
    return count
end

-- Returns a reason if the post is refused.
function Board:write(player, players, tick, board, text)
    local kind = Board.kinds[board]
    if not kind or not Text.valid(text) then return "invalid" end
    if tick < (player.nextPost or 0) then return "wait" end
    if kind.own and owned(self, board, player.number) >= kind.own then return "ads" end
    player.nextPost = tick + Board.pause
    local post = {id = self.serial + 1, board = board, number = player.number, likes = {}, count = 0,
                  name = player.characterName or player.name, text = Text.trim(text), at = clock.unix()}
    add(self, post)
    if self.database then
        self.database:write([[INSERT INTO posts (id, board, author, name, body, posted_at)
            VALUES ($1, $2, $3, $4, $5, to_timestamp($6)) ON CONFLICT DO NOTHING]],
            post.id, board, post.number, post.name, post.text, ("%.0f"):format(post.at))
    end
    prune(self, board)
    self.send(player.id, "board written " .. board)
    tell(self, board, function(reader) return "posts " .. board .. "\n" .. line(post, reader) end)
    for _, other in pairs(players) do
        if other ~= player and other.phone and self.readers[other] ~= board then
            self.send(other.id, "board new " .. board)
        end
    end
end

function Board:like(player, id, on)
    local post = self.posts[id]
    if not post or (post.likes[player.number] or false) == on then return end
    post.likes[player.number], post.count = on or nil, post.count + (on and 1 or -1)
    if self.database then
        self.database:write(on and "INSERT INTO likes (post, phone) VALUES ($1, $2) ON CONFLICT DO NOTHING"
            or "DELETE FROM likes WHERE post = $1 AND phone = $2", id, player.number)
    end
    tell(self, post.board, function(reader) return "posts " .. post.board .. "\n" .. line(post, reader) end)
end

-- Authors delete their own posts. The team, confirmed by the gateway, may delete any.
function Board:delete(player, id)
    local post = self.posts[id]
    if post and (post.number == player.number or player.admin) then remove(self, post) end
end

-- The database already removed the posts together with the number.
function Board:purge(number)
    for _, list in pairs(self.lists) do
        for i = #list, 1, -1 do
            if list[i].number == number then remove(self, list[i]) end
        end
    end
    for _, post in pairs(self.posts) do
        if post.likes[number] then post.likes[number], post.count = nil, post.count - 1 end
    end
end

return Board
