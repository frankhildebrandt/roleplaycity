package main

import (
	d "github.com/bwmarrin/discordgo"
	"testing"
)

func TestCommunityPermissions(t *testing.T) {
	b := bot{guild: "1", roles: map[string]string{leadership: "2", dev: "3", moderation: "4", staff: "5", support: "6"}}
	members := map[string]string{"serverleitung": "2", "entwicklung": "23", "ideen-intern": "23", "moderation": "24", "sicherheitsmeldungen": "24", "Teambesprechung": "25634", "team": "25634", "support-intern": "264"}
	for _, r := range layout(&d.Guild{}) {
		rules := b.permissions(r)
		if r.parent == team {
			if rules[0].ID != b.guild || rules[0].Deny&d.PermissionViewChannel == 0 {
				t.Errorf("%s is visible", r.name)
			}
			access := ""
			for _, role := range rules[1:] {
				if role.Allow&d.PermissionViewChannel != 0 {
					access += role.ID
				}
			}
			if access != members[r.name] {
				t.Error(r.name, access)
			}
		}
		if r.parent == info && rules[0].Deny&d.PermissionSendMessages == 0 {
			t.Error(r.name)
		}
		if r.kind == d.ChannelTypeGuildForum {
			write := int64(d.PermissionSendMessages | d.PermissionSendMessagesInThreads)
			if r.name == feedback {
				write = d.PermissionSendMessagesInThreads
			}
			if rules[0].Allow&write != write || rules[0].Allow&d.PermissionManageThreads != 0 {
				t.Error(r.name)
			}
			tags := forumTags(&d.Channel{Name: r.name})
			if len(tags) == 0 || len(tags) > 20 || tags[0].Moderated || !tags[len(tags)-1].Moderated {
				t.Error(r.name)
			}
			tags[0].ID = "1"
			again := forumTags(&d.Channel{Name: r.name, AvailableTags: tags})
			if len(again) != len(tags) || again[0].ID != "1" {
				t.Error("tag identities were lost")
			}
		}
	}
}

func TestOnlyTheTeamAsksInTheFeedbackForum(t *testing.T) {
	b := bot{guild: "1", roles: map[string]string{leadership: "2", dev: "3", moderation: "4"}}
	rules := b.permissions(feedbackForum)
	everyone := rules[0]
	if everyone.Deny&d.PermissionSendMessages == 0 || everyone.Allow&d.PermissionSendMessagesInThreads == 0 {
		t.Error("players must answer questions without opening their own")
	}
	asks := map[string]bool{}
	for _, role := range rules[1:] {
		asks[role.ID] = role.Allow&d.PermissionSendMessages != 0
	}
	if !asks["2"] || !asks["3"] || asks["4"] {
		t.Error("only leadership and development ask", asks)
	}
}
