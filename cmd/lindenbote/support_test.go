package main

import (
	"testing"

	d "github.com/bwmarrin/discordgo"
)

func TestSupportPermissions(t *testing.T) {
	b := bot{guild: "1", roles: map[string]string{leadership: "2", dev: "3", moderation: "4", staff: "5", support: "6"}}
	voices := 0
	for _, r := range layout(&d.Guild{}) {
		if !supportRoom(r) {
			for _, p := range b.permissions(r) {
				if p.ID == b.roles[staff] || p.ID == b.roles[support] {
					t.Fatalf("unrelated room %q would be modified", r.name)
				}
			}
			continue
		}
		rules := b.permissions(r)
		grants := map[string]int64{}
		for _, p := range rules {
			if p.ID == "" || p.Allow&p.Deny != 0 || p.Allow&(d.PermissionAdministrator|d.PermissionManageRoles|d.PermissionManageGuild) != 0 {
				t.Errorf("%s has unexpected permissions", r.name)
			}
			grants[p.ID] = p.Allow
		}
		if r.parent != support {
			continue
		}
		if r.kind == d.ChannelTypeGuildForum {
			if grants["6"]&d.PermissionManageThreads == 0 || (grants["5"]|grants["1"])&d.PermissionManageThreads != 0 {
				t.Errorf("%s forum roles", r.name)
			}
		}
		if r.kind != d.ChannelTypeGuildVoice {
			continue
		}
		voices++
		everyone := rules[0]
		const private = d.PermissionReadMessageHistory | d.PermissionSendMessages | d.PermissionUseSoundboard
		if everyone.Deny&private != private {
			t.Error(r.name, "voice chat must stay private")
		}
		if r.name == waiting {
			if everyone.Deny&d.PermissionVoiceSpeak == 0 || everyone.Allow&d.PermissionVoiceConnect == 0 {
				t.Error("waiting must be listen only")
			}
		} else if everyone.Deny&d.PermissionVoiceConnect == 0 || everyone.Allow&d.PermissionVoiceSpeak == 0 {
			t.Error(r.name, "members must be moved in")
		}
		const move = d.PermissionVoiceConnect | d.PermissionVoiceMoveMembers | d.PermissionVoiceSpeak
		for _, role := range []string{leadership, moderation, support} {
			if grants[b.roles[role]]&move != move {
				t.Error(r.name, role)
			}
		}
		if grants["3"]|grants["5"] != 0 {
			t.Error("team or development granted support voice access")
		}
	}
	if voices != 4 {
		t.Error("waiting room and three consultation rooms required")
	}
}
