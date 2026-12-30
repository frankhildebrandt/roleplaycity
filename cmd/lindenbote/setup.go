package main

import (
	"errors"
	"fmt"
	"log"
	"slices"
	"strings"

	d "github.com/bwmarrin/discordgo"
)

// Set up the guild or its support rooms without assigning roles to members.
func (b *bot) setup(g *d.Guild, onlySupport bool) error {
	if err := b.teamRoles(g.Roles); err != nil {
		return err
	}
	current, err := b.GuildChannels(g.ID)
	if err != nil {
		return err
	}
	order := []*d.Channel{}
	positions := map[d.ChannelType]int{}
	for _, r := range layout(g) {
		if onlySupport && !supportRoom(r) {
			continue
		}
		ch, err := b.room(current, r)
		if err != nil {
			return fmt.Errorf("%s: %w", r.name, err)
		}
		b.channels[r.name] = ch
		group := ch.Type
		if group == d.ChannelTypeGuildNews || group == d.ChannelTypeGuildForum {
			group = d.ChannelTypeGuildText
		}
		order = append(order, &d.Channel{ID: ch.ID, Position: positions[group]})
		positions[group]++
	}
	if onlySupport {
		return nil
	}
	return b.GuildChannelsReorder(g.ID, order)
}

// Limit a support rollout to its own rooms and shared team spaces.
func supportRoom(r room) bool {
	return r.name == support || r.parent == support || r.name == team ||
		(r.parent == team && (r.name == "team" || r.name == "support-intern" || r.name == "Teambesprechung"))
}

// A managed or ambiguous role must never receive permissions by name.
func roleID(roles []*d.Role, name string) (string, error) {
	var id string
	for _, role := range roles {
		if role.Name != name {
			continue
		}
		if role.Managed || id != "" || role.ID == "" {
			return "", fmt.Errorf("Rolle %s ist nicht eindeutig oder wird extern verwaltet", name)
		}
		id = role.ID
	}
	return id, nil
}

func (b *bot) teamRoles(existing []*d.Role) error {
	for _, team := range []struct {
		name  string
		color int
	}{
		{leadership, 0xe7a44d}, {dev, 0x21b4aa}, {moderation, 0x7d91e5},
		{staff, 0x8899a6}, {support, 0x36bc84},
	} {
		id, err := roleID(existing, team.name)
		if err != nil {
			return err
		}
		if id != "" {
			b.roles[team.name] = id
			continue
		}
		role, err := b.GuildRoleCreate(b.guild, &d.RoleParams{Name: team.name, Color: &team.color, Permissions: new(int64(0)), Hoist: new(true)})
		if err != nil {
			return err
		}
		b.roles[team.name] = role.ID
		log.Println("Rolle erstellt", role.Name)
	}
	return nil
}

// Adopt Discord's initial channels by id or name without deleting their history.
func findChannel(list []*d.Channel, r room) (*d.Channel, error) {
	var found *d.Channel
	for _, c := range list {
		if c.Type != r.kind {
			continue
		}
		if c.Name != r.name && (r.original == "" || (c.ID != r.original && c.Name != r.original)) {
			continue
		}
		if found != nil {
			return nil, errors.New("Kanal nicht eindeutig")
		}
		found = c
	}
	return found, nil
}

func (b *bot) room(current []*d.Channel, r room) (*d.Channel, error) {
	ch, err := findChannel(current, r)
	if err != nil {
		return nil, err
	}
	parent := ""
	if r.parent != "" {
		if b.channels[r.parent] == nil {
			return nil, errors.New("Kategorie fehlt")
		}
		parent = b.channels[r.parent].ID
	}
	rules := b.permissions(r)
	if ch == nil {
		ch, err = b.GuildChannelCreateComplex(b.guild, d.GuildChannelCreateData{
			Name: r.name, Type: r.kind, Topic: r.topic, ParentID: parent, PermissionOverwrites: rules,
		})
		if err != nil {
			return nil, err
		}
		log.Println("Kanal erstellt", ch.Name)
	}
	patch := &d.ChannelEdit{}
	if ch.Name != r.name {
		patch.Name = r.name
	}
	if ch.ParentID != parent {
		patch.ParentID = parent
	}
	if ch.Topic != r.topic {
		patch.Topic = r.topic
	}
	if rules != nil && !samePermissions(ch.PermissionOverwrites, rules) {
		patch.PermissionOverwrites = rules
	}
	if r.kind == d.ChannelTypeGuildForum {
		tags := forumTags(ch)
		if !slices.Equal(ch.AvailableTags, tags) {
			patch.AvailableTags = &tags
		}
		if ch.DefaultForumLayout != d.ForumLayoutListView {
			patch.DefaultForumLayout = new(d.ForumLayoutListView)
		}
	}
	if patch.Name != "" || patch.Topic != "" || patch.ParentID != "" || patch.PermissionOverwrites != nil || patch.AvailableTags != nil || patch.DefaultForumLayout != nil {
		log.Println("Kanal einrichten", r.name)
		ch, err = b.ChannelEdit(ch.ID, patch)
	}
	if err != nil {
		return nil, err
	}
	if ch.Type == d.ChannelTypeGuildForum && ch.Flags&d.ChannelFlagRequireTag == 0 {
		ch, err = b.requireTag(ch)
		if err != nil {
			return nil, err
		}
	}
	if ch.GuildID != b.guild || !strings.EqualFold(ch.Name, r.name) {
		return nil, errors.New("Kanalprüfung fehlgeschlagen")
	}
	if rules != nil && !samePermissions(ch.PermissionOverwrites, rules) {
		return nil, errors.New("Kanalrechte nicht übernommen")
	}
	return ch, nil
}

// Discord checks the tags on the stored channel before accepting REQUIRE_TAG.
func (b *bot) requireTag(ch *d.Channel) (*d.Channel, error) {
	if !slices.ContainsFunc(ch.AvailableTags, func(t d.ForumTag) bool { return !t.Moderated }) {
		return nil, errors.New("Öffentliche Themen fehlen")
	}
	return b.ChannelEdit(ch.ID, &d.ChannelEdit{Flags: new(ch.Flags | d.ChannelFlagRequireTag)})
}

func samePermissions(actual, wanted []*d.PermissionOverwrite) bool {
	if len(actual) != len(wanted) {
		return false
	}
	for _, r := range wanted {
		if !slices.ContainsFunc(actual, func(a *d.PermissionOverwrite) bool { return *r == *a }) {
			return false
		}
	}
	return true
}
