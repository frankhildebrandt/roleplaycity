//go:build unix

package main

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"regexp"
	"strings"
	"time"

	"github.com/coreos/go-oidc/v3/oidc"
	"github.com/frankhildebrandt/roleplaycity/internal/release"
)

const issuer = "https://token.actions.githubusercontent.com"
const repository = "frankhildebrandt/roleplaycity"
const mainRef = "refs/heads/main"
const workflow = repository + "/.github/workflows/build.yml@" + mainRef

var revisionPattern = regexp.MustCompile("^[a-f0-9]{40}$")
var digestPattern = regexp.MustCompile("^[a-f0-9]{64}$")
var unauthorized = errors.New("untrusted build")

type claims struct {
	Repository   string      `json:"repository"`
	RepositoryID json.Number `json:"repository_id"`
	OwnerID      json.Number `json:"repository_owner_id"`
	Ref          string      `json:"ref"`
	Event        string      `json:"event_name"`
	Workflow     string      `json:"workflow_ref"`
	JobWorkflow  string      `json:"job_workflow_ref"`
	WorkflowSHA  string      `json:"workflow_sha"`
	SHA          string      `json:"sha"`
	Run          json.Number `json:"run_number"`
	Attempt      json.Number `json:"run_attempt"`
}

func (c claims) build(subject string) (release.Build, error) {
	invalid := release.Build{}
	if c.Repository != repository || c.RepositoryID != "1513194925" || c.OwnerID != "458175" || c.Event != "push" || c.Ref != mainRef || c.Workflow != workflow || c.WorkflowSHA != c.SHA || !revisionPattern.MatchString(c.SHA) {
		return invalid, unauthorized
	}
	if c.JobWorkflow != "" && c.JobWorkflow != workflow {
		return invalid, unauthorized
	}
	if subject != "repo:"+repository+":ref:"+mainRef && subject != "repo:frankhildebrandt@458175/roleplaycity@1513194925:ref:"+mainRef {
		return invalid, unauthorized
	}
	run, err := c.Run.Int64()
	if err != nil || run < 1 || run > 1e12 {
		return invalid, unauthorized
	}
	n, err := c.Attempt.Int64()
	if err != nil || n < 1 || n >= 1_000_000 {
		return invalid, unauthorized
	}
	return release.Build{Revision: c.SHA, Sequence: uint64(run*1_000_000 + n)}, nil
}

type authenticate func(*http.Request, string) (release.Build, error)

// Each OIDC identity is issued for the SHA-256 digest of exactly one upload.
func github(provider *oidc.Provider, origin string) authenticate {
	return func(r *http.Request, digest string) (release.Build, error) {
		raw, ok := strings.CutPrefix(r.Header.Get("Authorization"), "Bearer ")
		if !ok || len(raw) > 16384 {
			return release.Build{}, unauthorized
		}
		ctx, cancel := context.WithTimeout(r.Context(), 12*time.Second)
		defer cancel()
		verifier := provider.Verifier(&oidc.Config{ClientID: origin + "/deploy/" + digest, SupportedSigningAlgs: []string{oidc.RS256}})
		identity, err := verifier.Verify(ctx, raw)
		if err != nil {
			return release.Build{}, unauthorized
		}
		var c claims
		if identity.Claims(&c) != nil {
			return release.Build{}, unauthorized
		}
		return c.build(identity.Subject)
	}
}
