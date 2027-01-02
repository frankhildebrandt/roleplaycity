// Package journal describes what the game reports to the team and carries it between the local services.
package journal

// Person is somebody in an event. The game names the account by its pseudonym. The gateway replaces it with the
// Discord ID, so the game never learns the ID and the bot never sees the pseudonym.
type Person struct {
	Account  string  `json:"account,omitempty"`
	Discord  string  `json:"discord,omitempty"`
	Figure   string  `json:"figure,omitempty"`
	Distance float64 `json:"distance,omitempty"`
}

// Blow sums up everything one person did to another one within the same encounter. Speed in km/h marks a vehicle.
type Blow struct {
	By       Person  `json:"by"`
	Of       Person  `json:"of"`
	Means    string  `json:"means"`
	Hits     int     `json:"hits"`
	Distance float64 `json:"distance"`
	Speed    int     `json:"speed,omitempty"`
	Down     bool    `json:"down,omitempty"`
}

// Item is a row of things that changed hands. Depth counts the bags around it.
type Item struct {
	Name   string `json:"name"`
	Count  int    `json:"count"`
	Serial string `json:"serial,omitempty"`
	Depth  int    `json:"depth,omitempty"`
}

// The kinds of events.
const (
	Login     = "login"
	Logout    = "logout"
	Collapse  = "collapse"
	Death     = "death"
	Suspicion = "suspicion"
	Transfer  = "transfer"
	Ticket    = "ticket"
	Lost      = "lost"
	Release   = "release"
)

// Event is one report. Session is a random name for one stay in the game, so a logout counts only once.
type Event struct {
	Kind    string   `json:"kind"`
	At      int64    `json:"at"`
	Session string   `json:"session,omitempty"`
	Version string   `json:"version,omitempty"`
	Seconds int      `json:"seconds,omitempty"`
	Reason  string   `json:"reason,omitempty"`
	Person  *Person  `json:"person,omitempty"`
	Culprit *Person  `json:"culprit,omitempty"`
	Near    []Person `json:"near,omitempty"`
	Blows   []Blow   `json:"blows,omitempty"`
	Means   string   `json:"means,omitempty"`
	Place   string   `json:"place,omitempty"`
	X       float64  `json:"x,omitempty"`
	Y       float64  `json:"y,omitempty"`
	Z       float64  `json:"z,omitempty"`
	Text    string   `json:"text,omitempty"`
	Deed    string   `json:"deed,omitempty"`
	Taken   []Item   `json:"taken,omitempty"`
	Given   []Item   `json:"given,omitempty"`
	Of      string   `json:"of,omitempty"`
	Count   int      `json:"count,omitempty"`
}

// People lists everybody the event names.
func (e *Event) People() []*Person {
	var all []*Person
	for _, one := range []*Person{e.Person, e.Culprit} {
		if one != nil {
			all = append(all, one)
		}
	}
	for i := range e.Near {
		all = append(all, &e.Near[i])
	}
	for i := range e.Blows {
		all = append(all, &e.Blows[i].By, &e.Blows[i].Of)
	}
	return all
}
