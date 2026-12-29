package main

import (
	"bytes"
	"context"
	"errors"
	"image/jpeg"
	"net/http"
	"time"

	d "github.com/bwmarrin/discordgo"
)

const photoChannel = "bilder-aus-dem-spiel"
const maxPhoto = 1536 * 1024

// Decode only the bounded share copy. No filenames, metadata or trailing input
// supplied by a game client are forwarded to Discord.
func cleanPhoto(data []byte) (*bytes.Buffer, error) {
	header, err := jpeg.DecodeConfig(bytes.NewReader(data))
	if err != nil || len(data) > maxPhoto || header.Width != 1920 || header.Height != 1080 {
		return nil, errors.New("ungültige Bildgröße")
	}
	pixels, err := jpeg.Decode(bytes.NewReader(data))
	if err != nil {
		return nil, err
	}
	var clean bytes.Buffer
	if err := jpeg.Encode(&clean, pixels, &jpeg.Options{Quality: 94}); err != nil {
		return nil, err
	}
	return &clean, nil
}

// Pin the channel discovered at startup. A rename or deletion must never
// redirect an approved picture to another channel or guild.
func (b *bot) pictureTarget(ctx context.Context) (*d.Channel, error) {
	initial := b.channels[photoChannel]
	if initial == nil || initial.ID == "" {
		return nil, errors.New("Bilderkanal fehlt")
	}
	channel, err := b.Channel(initial.ID, d.WithContext(ctx))
	if err != nil {
		return nil, err
	}
	if channel.ID != initial.ID || channel.GuildID != b.guild || channel.Name != photoChannel || channel.Type != d.ChannelTypeGuildText {
		return nil, errors.New("Bilderkanal wurde geändert")
	}
	return channel, nil
}

// Check the deployment without sending any message or attachment.
func (b *bot) checkPictures() error {
	ctx, cancel := context.WithTimeout(context.Background(), 12*time.Second)
	defer cancel()
	target, err := b.pictureTarget(ctx)
	if err != nil {
		return err
	}
	have, err := b.UserChannelPermissions(b.app, target.ID, d.WithContext(ctx))
	if err != nil {
		return err
	}
	const need = d.PermissionViewChannel | d.PermissionSendMessages | d.PermissionAttachFiles
	if have&need != need && have&d.PermissionAdministrator == 0 {
		return errors.New("Kanal, Nachrichten oder Dateianhänge für den Lindenboten gesperrt")
	}
	return nil
}

// Do not retry a write with an uncertain outcome. The player can check the channel first.
func (b *bot) sendPhoto(data []byte) string {
	file, err := cleanPhoto(data)
	if err != nil {
		return "invalid"
	}
	ctx, cancel := context.WithTimeout(context.Background(), 16*time.Second)
	defer cancel()
	target, err := b.pictureTarget(ctx)
	if err != nil {
		return "offline"
	}
	message, err := b.ChannelMessageSendComplex(target.ID, &d.MessageSend{
		Files:           []*d.File{{Name: "Lindenholm.jpg", ContentType: "image/jpeg", Reader: file}},
		AllowedMentions: &d.MessageAllowedMentions{},
	}, d.WithContext(ctx), d.WithRestRetries(0), d.WithRetryOnRatelimit(false))
	if err != nil {
		var api *d.RESTError
		if errors.As(err, &api) && api.Response != nil && api.Response.StatusCode >= http.StatusBadRequest && api.Response.StatusCode < 500 {
			return "refused"
		}
		return "unknown"
	}
	if message == nil || message.ChannelID != target.ID || message.ID == "" || len(message.Attachments) != 1 {
		return "unknown"
	}
	return "sent"
}
