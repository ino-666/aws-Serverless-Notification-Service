package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"os"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
)

type DiscordPayload struct {
	Content string `json:"content"`
}

func handler(ctx context.Context, event events.SQSEvent) error {
	webhook := os.Getenv("DISCORD_WEBHOOK_URL")

	for _, record := range event.Records {
		fmt.Println("INFO Received:", record.Body)

		payload := DiscordPayload{
			Content: "フォーム回答がありました: " + record.Body,
		}
		body, _ := json.Marshal(payload)

		resp, err := http.Post(webhook, "application/json", bytes.NewBuffer(body))
		if err != nil {
			fmt.Println("ERROR HTTP:", err)
			return err
		}
		defer resp.Body.Close()

		fmt.Println("INFO Discord Response Status:", resp.Status)
	}
	return nil
}

func main() {
	lambda.Start(handler)
}