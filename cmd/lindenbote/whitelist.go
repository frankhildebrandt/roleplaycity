package main

import (
	"context"
	"encoding/binary"
	"errors"
	"io"
	"log"
	"net"
	"net/http"
	"os"
	"regexp"
	"strings"
	"time"

	d "github.com/bwmarrin/discordgo"
)

var memberPair = regexp.MustCompile("^([0-9]{17,20}) ([0-9]{17,20})$")

// The operator configures the only role this bot ever assigns. A role with rights beyond
// everybody's is refused, so a wrong ID can never promote a player.
func (b *bot) whitelistRole(ctx context.Context) (*d.Role, []*d.Role, error) {
	id := os.Getenv("RPC_DISCORD_WHITELIST_ROLE")
	if id == "" || id == b.guild {
		return nil, nil, errors.New("Whitelist-Rolle ist nicht konfiguriert")
	}
	roles, err := b.GuildRoles(b.guild, d.WithContext(ctx), d.WithRestRetries(0), d.WithRetryOnRatelimit(false))
	if err != nil {
		return nil, nil, err
	}
	role, err := b.harmless(roles, id)
	return role, roles, err
}

func (b *bot) harmless(roles []*d.Role, id string) (*d.Role, error) {
	var role *d.Role
	var common int64
	for _, r := range roles {
		if r.ID == id {
			role = r
		}
		if r.ID == b.guild {
			common = r.Permissions
		}
	}
	if role == nil || role.Managed || role.Permissions&^common != 0 {
		return nil, errors.New("Whitelist-Rolle fehlt oder hat eigene Serverrechte")
	}
	return role, nil
}

// Create the role once, without rights and without members. Later runs return the same role.
// A configured role that no longer exists is an error, because a new one would withdraw every whitelist.
func (b *bot) createWhitelist() (string, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 12*time.Second)
	defer cancel()
	if os.Getenv("RPC_DISCORD_WHITELIST_ROLE") != "" {
		role, _, err := b.whitelistRole(ctx)
		if err != nil {
			return "", err
		}
		return role.ID, nil
	}
	roles, err := b.GuildRoles(b.guild, d.WithContext(ctx))
	if err != nil {
		return "", err
	}
	id, err := roleID(roles, "Whitelist")
	if err != nil {
		return "", err
	}
	if id != "" {
		_, err = b.harmless(roles, id)
		return id, err
	}
	role, err := b.GuildRoleCreate(b.guild, &d.RoleParams{Name: "Whitelist", Permissions: new(int64(0)), Hoist: new(false), Mentionable: new(false)},
		d.WithContext(ctx), d.WithRestRetries(0), d.WithAuditLogReason("Whitelist für den Flughafen eingerichtet"))
	if err != nil {
		return "", err
	}
	log.Println("Rolle erstellt", role.Name)
	return role.ID, nil
}

// Check the deployment without changing any member.
func (b *bot) checkWhitelist() error {
	ctx, cancel := context.WithTimeout(context.Background(), 12*time.Second)
	defer cancel()
	target, roles, err := b.whitelistRole(ctx)
	if err != nil {
		return err
	}
	me, err := b.GuildMember(b.guild, b.app, d.WithContext(ctx))
	if err != nil {
		return err
	}
	var have int64
	above := false
	for _, role := range roles {
		own := role.ID == b.guild
		for _, id := range me.Roles {
			own = own || id == role.ID
		}
		if own {
			have |= role.Permissions
			above = above || role.ID != b.guild && outranks(role, target)
		}
	}
	if have&(d.PermissionManageRoles|d.PermissionAdministrator) == 0 {
		return errors.New("Dem Lindenboten fehlt das Recht „Rollen verwalten“")
	}
	if !above {
		return errors.New("Die Rolle des Lindenboten muss über der Whitelist-Rolle stehen")
	}
	return nil
}

// Discord creates every role at position 1. Among equals the older role, with the smaller ID, stands higher.
func outranks(a, b *d.Role) bool {
	if a.Position != b.Position {
		return a.Position > b.Position
	}
	if len(a.ID) != len(b.ID) {
		return len(a.ID) < len(b.ID)
	}
	return a.ID < b.ID
}

// The gateway has verified both players. Record the officer in Discord's audit log.
func (b *bot) grantWhitelist(member, officer string) string {
	ctx, cancel := context.WithTimeout(context.Background(), 9*time.Second)
	defer cancel()
	role, _, err := b.whitelistRole(ctx)
	if err == nil {
		err = b.GuildMemberRoleAdd(b.guild, member, role.ID, d.WithContext(ctx), d.WithRestRetries(0),
			d.WithRetryOnRatelimit(false), d.WithAuditLogReason("Whitelist im Spiel vergeben von "+officer))
	}
	if err == nil {
		return "granted"
	}
	var api *d.RESTError
	if errors.As(err, &api) && api.Response != nil {
		log.Printf("Whitelist nicht vergeben, Discord HTTP %d", api.Response.StatusCode)
		switch api.Response.StatusCode {
		case http.StatusUnauthorized, http.StatusForbidden:
			return "denied"
		case http.StatusNotFound:
			return "refused"
		}
		return "offline"
	}
	log.Print("Whitelist nicht vergeben: ", err)
	if role == nil && ctx.Err() == nil {
		return "denied"
	}
	return "offline"
}

// One length-prefixed pair of member and officer in, one fixed status out.
func serveWhitelist(conn net.Conn, grant func(member, officer string) string) {
	defer conn.Close()
	conn.SetDeadline(time.Now().Add(12 * time.Second))
	var size uint32
	if err := binary.Read(conn, binary.BigEndian, &size); err != nil || size == 0 || size > 41 {
		return
	}
	data := make([]byte, size)
	if _, err := io.ReadFull(conn, data); err != nil || !memberPair.Match(data) {
		return
	}
	member, officer, _ := strings.Cut(string(data), " ")
	io.WriteString(conn, grant(member, officer))
}
