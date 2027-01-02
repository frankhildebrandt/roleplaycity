package access

import (
	"fmt"
	"slices"
)

// The whitelist belongs to a player rather than the team. It travels in the same verified record.
type teamRole struct{ name, id string }

// Keep the admission order stable even if Discord reorders the member's roles.
func (c Config) teamRoles() ([]teamRole, error) {
	seen := map[string]bool{c.ClientID: true, c.GuildID: true, c.ResetRoleID: true}
	var roles []teamRole
	for _, role := range []teamRole{
		{"team", c.TeamRoleID},
		{"support", c.SupportRoleID},
		{"moderation", c.ModerationRoleID},
		{"development", c.DevelopmentRoleID},
		{"leadership", c.LeadershipRoleID},
		{"gamemaster", c.GameMasterRoleID},
		{"whitelist", c.WhitelistRoleID},
	} {
		if role.id == "" {
			continue
		}
		if !snowflake(role.id) || seen[role.id] {
			return nil, fmt.Errorf("invalid or duplicate Discord %s role ID", role.name)
		}
		seen[role.id] = true
		roles = append(roles, role)
	}
	return roles, nil
}

// Rebuild the complete set on every verified membership response, including removals.
func (d *discord) memberTeamRoles(ids []string) []string {
	var names []string
	for _, role := range d.teamRoles {
		if slices.Contains(ids, role.id) {
			names = append(names, role.name)
		}
	}
	return names
}
