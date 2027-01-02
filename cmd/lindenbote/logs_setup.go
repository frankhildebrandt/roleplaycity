package main

import (
	"context"
	"errors"
	"fmt"
	"log"
	"slices"
	"time"

	d "github.com/bwmarrin/discordgo"
)

const (
	logs        = "Serverlogs · intern"
	projectLead = "Projektleitung"
	logReader   = "Logzugriff"

	loginLog    = "log-anmeldungen"
	logoutLog   = "log-abmeldungen"
	deathLog    = "log-tode"
	violenceLog = "log-rdm-vdm"
	transferLog = "log-überfälle-zustecken"
	ticketLog   = "log-support-tickets"
)

// The rooms stay out of layout, so no other command creates or changes them.
func logRooms() []room {
	const chat = d.ChannelTypeGuildText
	return []room{
		{logs, "", "", d.ChannelTypeGuildCategory, ""},
		{loginLog, logs, "", chat, "Wer wann ins Spiel gekommen ist. Nur intern."},
		{logoutLog, logs, "", chat, "Wer wann gegangen ist, wie lange die Sitzung ging und warum sie endete. Nur intern."},
		{deathLog, logs, "", chat, "Bewusstlosigkeit und endgültige Tode mit Ursache und Ort. Nur intern."},
		{violenceLog, logs, "", chat, "Angriffe mit Waffen und Fahrzeugen als Verdacht. Was gemeint war, weiß der Server nicht. Nur intern."},
		{transferLog, logs, "", chat, "Überfälle und heimlich Zugestecktes mit allen Gegenständen. Nur intern."},
		{ticketLog, logs, "", chat, "Hilferufe aus dem Spiel mit Bild, Ort und Umstehenden. Nur intern."},
	}
}

const readLogs = d.PermissionViewChannel | d.PermissionReadMessageHistory
const writeLogs = readLogs | d.PermissionSendMessages | d.PermissionAttachFiles

// Nobody but the bot writes here. Every other role, the team roles included, sees nothing.
func (b *bot) logRules() []*d.PermissionOverwrite {
	rules := []*d.PermissionOverwrite{
		{ID: b.guild, Deny: d.PermissionViewChannel | d.PermissionSendMessages | d.PermissionSendMessagesInThreads |
			d.PermissionCreatePublicThreads | d.PermissionCreatePrivateThreads | d.PermissionAddReactions},
		{ID: b.app, Type: d.PermissionOverwriteTypeMember, Allow: writeLogs},
	}
	for _, name := range []string{leadership, projectLead, logReader} {
		rules = append(rules, &d.PermissionOverwrite{ID: b.roles[name], Allow: readLogs})
	}
	return rules
}

// Both leading roles exist already. A missing or ambiguous one is an error, because the bot must not invent it.
func (b *bot) findLogRoles(roles []*d.Role) error {
	for _, name := range []string{leadership, projectLead, logReader} {
		id, err := roleID(roles, name)
		if err != nil {
			return err
		}
		if id == "" && name != logReader {
			return fmt.Errorf("Rolle %s fehlt auf Discord. Nichts geändert", name)
		}
		b.roles[name] = id
	}
	return nil
}

// Create the log rooms and the role for reading them. Everything is checked before the first change, and a second run
// changes nothing. No member receives the role here.
func (b *bot) setupLogs(g *d.Guild) error {
	if err := b.findLogRoles(g.Roles); err != nil {
		return err
	}
	current, err := b.GuildChannels(g.ID)
	if err != nil {
		return err
	}
	for _, r := range logRooms() {
		if _, err := findChannel(current, r); err != nil {
			return fmt.Errorf("%s: %w. Nichts geändert", r.name, err)
		}
	}
	if b.roles[logReader] == "" {
		role, err := b.GuildRoleCreate(b.guild, &d.RoleParams{Name: logReader, Permissions: new(int64(0)), Hoist: new(false), Mentionable: new(false)})
		if err != nil {
			return err
		}
		b.roles[logReader] = role.ID
		log.Println("Rolle erstellt", role.Name)
	}
	for _, r := range logRooms() {
		ch, err := b.room(current, r)
		if err != nil {
			return fmt.Errorf("%s: %w", r.name, err)
		}
		b.channels[r.name] = ch
	}
	return nil
}

// Check rooms, readers and the rights of the bot without changing or sending anything.
func (b *bot) checkLogs(g *d.Guild) error {
	if err := b.findLogRoles(g.Roles); err != nil {
		return err
	}
	if b.roles[logReader] == "" {
		return errors.New("Rolle " + logReader + " fehlt")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	for _, r := range logRooms() {
		ch := b.channels[r.name]
		if ch == nil || ch.Type != r.kind {
			return errors.New("Kanal " + r.name + " fehlt")
		}
		if !samePermissions(ch.PermissionOverwrites, b.logRules()) {
			return errors.New("Rechte von " + r.name + " wurden geändert")
		}
		have, err := b.UserChannelPermissions(b.app, ch.ID, d.WithContext(ctx))
		if err != nil {
			return err
		}
		if have&writeLogs != writeLogs && have&d.PermissionAdministrator == 0 {
			return errors.New("Dem Lindenboten fehlen Rechte in " + r.name)
		}
	}
	return nil
}

var errNoTarget = errors.New("Logkanal fehlt oder wurde geändert")

// A renamed, moved or opened room must not receive private reports.
func (b *bot) logTarget(ctx context.Context, name string) (*d.Channel, error) {
	initial := b.channels[name]
	if initial == nil || initial.ID == "" {
		return nil, errNoTarget
	}
	ch, err := b.Channel(initial.ID, d.WithContext(ctx))
	if err != nil {
		return nil, err
	}
	hidden := slices.ContainsFunc(ch.PermissionOverwrites, func(p *d.PermissionOverwrite) bool {
		return p.ID == b.guild && p.Deny&d.PermissionViewChannel != 0
	})
	if ch.ID != initial.ID || ch.GuildID != b.guild || ch.Name != name || ch.Type != d.ChannelTypeGuildText || !hidden {
		log.Print("Logkanal wurde geändert oder ist öffentlich: ", name)
		return nil, errNoTarget
	}
	return ch, nil
}
