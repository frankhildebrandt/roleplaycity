package main

import (
	"bytes"
	"encoding/binary"
	"encoding/json"
	"errors"
	"io"
	"net"
	"net/http"
	"strings"
	"testing"
	"time"

	d "github.com/bwmarrin/discordgo"
)

func TestWhitelistAssignsOnlyTheConfiguredRole(t *testing.T) {
	const guild, app, whitelist = "12345678901234567", "12345678901234599", "12345678901234511"
	const member, officer = "12345678901234522", "12345678901234533"
	t.Setenv("RPC_DISCORD_WHITELIST_ROLE", whitelist)
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	b := bot{Session: s, app: app, guild: guild}
	target := d.Role{ID: whitelist, Position: 2, Permissions: 8 << 4}
	own := d.Role{ID: "12345678901234544", Position: 5, Permissions: d.PermissionManageRoles}
	status, puts := 204, 0
	s.Client.Transport = roundTrip(func(r *http.Request) (*http.Response, error) {
		reply := func(code int, value any) (*http.Response, error) {
			data, _ := json.Marshal(value)
			return &http.Response{StatusCode: code, Header: http.Header{}, Body: io.NopCloser(bytes.NewReader(data))}, nil
		}
		switch {
		case r.Method == "GET" && strings.HasSuffix(r.URL.Path, "/guilds/"+guild+"/roles"):
			return reply(200, []d.Role{{ID: guild, Permissions: 8 << 4}, target, own})
		case r.Method == "GET" && strings.HasSuffix(r.URL.Path, "/guilds/"+guild+"/members/"+app):
			return reply(200, d.Member{User: &d.User{ID: app}, Roles: []string{own.ID}})
		case r.Method == "PUT" && strings.HasSuffix(r.URL.Path, "/guilds/"+guild+"/members/"+member+"/roles/"+whitelist):
			puts++
			if !strings.HasSuffix(r.Header.Get("X-Audit-Log-Reason"), officer) {
				t.Error("the audit log must name the officer")
			}
			if status == 0 {
				return nil, errors.New("connection lost")
			}
			return reply(status, map[string]any{"code": 0})
		}
		t.Fatalf("unexpected request %s %s", r.Method, r.URL.Path)
		return nil, nil
	})
	for code, want := range map[int]string{204: "granted", 403: "denied", 404: "refused", 429: "offline", 500: "offline", 0: "offline"} {
		status = code
		before := puts
		if got := b.grantWhitelist(member, officer); got != want || puts != before+1 {
			t.Fatalf("HTTP %d: %s after %d requests", code, got, puts-before)
		}
	}
	if err := b.checkWhitelist(); err != nil {
		t.Fatal(err)
	}
	own.Position = 1
	if b.checkWhitelist() == nil {
		t.Fatal("the bot must stand above the whitelist role")
	}
	// Equal positions are common, because Discord creates every role at position 1.
	own.Position = target.Position
	if b.checkWhitelist() == nil {
		t.Fatal("among equals the younger role stands lower")
	}
	older := own.ID
	own.ID = "12345678901234500"
	if err := b.checkWhitelist(); err != nil {
		t.Fatal("among equals the older role stands higher: ", err)
	}
	own.ID = older
	own.Position, own.Permissions = 5, 0
	if b.checkWhitelist() == nil {
		t.Fatal("the bot needs the right to manage roles")
	}
	// A wrong ID must never hand out rights, not even to a member of the team.
	before := puts
	target.Permissions |= d.PermissionManageMessages
	if b.grantWhitelist(member, officer) != "denied" || b.checkWhitelist() == nil {
		t.Fatal("a role with rights was accepted")
	}
	target.Permissions, target.Managed = 0, true
	if b.grantWhitelist(member, officer) != "denied" {
		t.Fatal("a managed role was accepted")
	}
	for _, id := range []string{"", guild, "12345678901234555"} {
		t.Setenv("RPC_DISCORD_WHITELIST_ROLE", id)
		if b.grantWhitelist(member, officer) != "denied" {
			t.Fatal("accepted role", id)
		}
	}
	if puts != before {
		t.Fatal("a rejected role reached Discord")
	}
}

func TestWhitelistRoleIsCreatedOnce(t *testing.T) {
	const guild, created = "12345678901234567", "12345678901234511"
	s, err := d.New("Bot test")
	if err != nil {
		t.Fatal(err)
	}
	b := bot{Session: s, guild: guild}
	everyone := d.Role{ID: guild, Name: "@everyone", Permissions: 8 << 4}
	roles, posts := []d.Role{everyone}, 0
	s.Client.Transport = roundTrip(func(r *http.Request) (*http.Response, error) {
		if !strings.HasSuffix(r.URL.Path, "/guilds/"+guild+"/roles") {
			t.Fatalf("unexpected request %s %s", r.Method, r.URL.Path)
		}
		var value any = roles
		if r.Method == "POST" {
			posts++
			var sent map[string]any
			if json.NewDecoder(r.Body).Decode(&sent) != nil || sent["name"] != "Whitelist" || sent["permissions"] != "0" {
				t.Fatal("the new role must not carry any rights", sent)
			}
			role := d.Role{ID: created, Name: "Whitelist"}
			roles, value = append(roles, role), role
		}
		data, _ := json.Marshal(value)
		return &http.Response{StatusCode: 200, Header: http.Header{}, Body: io.NopCloser(bytes.NewReader(data))}, nil
	})
	t.Setenv("RPC_DISCORD_WHITELIST_ROLE", "")
	for range 2 {
		if id, err := b.createWhitelist(); err != nil || id != created || posts != 1 {
			t.Fatal(id, err, posts)
		}
	}
	t.Setenv("RPC_DISCORD_WHITELIST_ROLE", created)
	if id, err := b.createWhitelist(); err != nil || id != created {
		t.Fatal(id, err)
	}
	t.Setenv("RPC_DISCORD_WHITELIST_ROLE", "12345678901234555")
	if _, err := b.createWhitelist(); err == nil {
		t.Fatal("a configured role was replaced")
	}
	t.Setenv("RPC_DISCORD_WHITELIST_ROLE", "")
	for _, found := range [][]d.Role{
		{everyone, {ID: created, Name: "Whitelist", Permissions: d.PermissionManageMessages}},
		{everyone, {ID: created, Name: "Whitelist", Managed: true}},
		{everyone, {ID: created, Name: "Whitelist"}, {ID: "12345678901234512", Name: "Whitelist"}},
	} {
		roles = found
		if _, err := b.createWhitelist(); err == nil {
			t.Fatal("adopted an unsafe or ambiguous role")
		}
	}
	if posts != 1 {
		t.Fatal("created a second role")
	}
}

func TestWhitelistPipe(t *testing.T) {
	const pair = "12345678901234522 12345678901234533"
	for request, want := range map[string]string{
		pair: "granted", "": "", "1 2": "", pair + " ": "", pair + "00000000": "", "x" + pair[1:]: "", strings.Replace(pair, " ", "/", 1): "",
	} {
		client, server := net.Pipe()
		client.SetDeadline(time.Now().Add(2 * time.Second))
		go serveWhitelist(server, func(member, officer string) string {
			if member+" "+officer != pair {
				t.Error("wrong accounts")
			}
			return "granted"
		})
		go client.Write(append(binary.BigEndian.AppendUint32(nil, uint32(len(request))), request...))
		answer, _ := io.ReadAll(client)
		client.Close()
		if string(answer) != want {
			t.Fatalf("%q: %q", request, answer)
		}
	}
}
