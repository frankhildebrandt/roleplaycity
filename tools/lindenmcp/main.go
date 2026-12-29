// Command lindenmcp connects an MCP client on stdio to a local, opt-in game client.
package main

import (
	"context"
	"flag"
	"log"
	"os"
	"path/filepath"

	"github.com/modelcontextprotocol/go-sdk/mcp"
)

type workshop struct {
	root, game, dir string
}

func main() {
	project := flag.String("project", "../..", "RoleplayCity checkout")
	game := flag.String("game", "build-gpu/roleplaycity", "local authoring build")
	flag.Parse()
	root, err := filepath.Abs(*project)
	if err != nil {
		log.Fatal(err)
	}
	if !filepath.IsAbs(*game) {
		*game = filepath.Join(root, *game)
	}
	home := os.Getenv("LOCALAPPDATA")
	if home == "" {
		home, err = os.UserHomeDir()
		if err != nil {
			log.Fatal(err)
		}
	}
	w := workshop{root, *game, filepath.Join(home, ".roleplaycity", "linden", "werkstatt")}
	if err := w.server().Run(context.Background(), &mcp.StdioTransport{}); err != nil {
		log.Fatal(err)
	}
}
