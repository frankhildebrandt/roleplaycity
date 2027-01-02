-- Append one SQL string per migration. Published steps are immutable and the previous server must
-- still be able to work with the result, because a failed release returns to it.
return {[[
CREATE TABLE phones (
    number integer PRIMARY KEY CHECK (number BETWEEN 100000 AND 999999),
    figure text NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE contacts (
    owner integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    number integer NOT NULL,
    name text NOT NULL,
    blocked boolean NOT NULL DEFAULT false,
    PRIMARY KEY (owner, number)
);
CREATE TABLE posts (
    id bigint PRIMARY KEY,
    board text NOT NULL,
    author integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    name text NOT NULL,
    body text NOT NULL,
    posted_at timestamptz NOT NULL
);
CREATE INDEX posts_author ON posts (author);
CREATE TABLE likes (
    post bigint NOT NULL REFERENCES posts ON DELETE CASCADE,
    phone integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    PRIMARY KEY (post, phone)
);
CREATE INDEX likes_phone ON likes (phone);
CREATE TABLE calls (
    id bigint PRIMARY KEY,
    owner integer NOT NULL REFERENCES phones ON DELETE CASCADE,
    number integer NOT NULL,
    outgoing boolean NOT NULL,
    missed boolean NOT NULL,
    seconds integer NOT NULL,
    ended_at timestamptz NOT NULL
);
CREATE INDEX calls_owner ON calls (owner);
CREATE TABLE consents (
    account text NOT NULL,
    version smallint NOT NULL,
    agreed_at timestamptz NOT NULL,
    PRIMARY KEY (account, version)
)
]], require("games.linden.records.schema"), require("games.linden.garage.schema"),
require("games.linden.jobs.schema"), [[
ALTER TABLE job_members ADD COLUMN shift_desk integer NOT NULL DEFAULT 0
]], require("games.linden.police.schema"), require("games.linden.ownership.schema"), [[
ALTER TABLE firearms ADD COLUMN bag text NOT NULL DEFAULT ''
]], require("games.linden.ownership.sale.schema"), require("games.linden.tenancy.schema"),
require("games.linden.jobs.extras_schema"), require("games.linden.fate.schema"),
require("games.linden.social.profile.schema"),
require("games.linden.social.messages.schema"),
require("games.linden.social.mail.schema"),
require("games.linden.social.numbers.schema"), require("games.linden.treasury.schema"),
require("games.linden.jobs.business_schema"),
require("games.linden.creations.schema"),
require("games.linden.robbery.schema"),
require("games.linden.payphone.schema")}
