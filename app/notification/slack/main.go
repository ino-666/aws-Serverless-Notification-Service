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

// Slack用のペイロード構造体
type SlackPayload struct {
	Text string `json:"text"`
}

func handler(ctx context.Context, event events.SQSEvent) error {
	webhook := os.Getenv("SLACK_WEBHOOK_URL")

	for _, record := range event.Records {
		fmt.Println("INFO received body:", record.Body)

		payload := SlackPayload{
			Text: "フォーム回答がありました:\n" + record.Body,
		}
		body, err := json.Marshal(payload)
		if err != nil {
			fmt.Println("ERROR Marshal:", err)
			continue
		}

		// Webhookへ送信
		resp, err := http.Post(webhook, "application/json", bytes.NewBuffer(body))
		if err != nil {
			fmt.Println("ERROR HTTP POST:", err)
			return err
		}
		defer resp.Body.Close()

		fmt.Printf("INFO Slack response status: %s\n", resp.Status)
		
		if resp.StatusCode != http.StatusOK {
			fmt.Printf("ERROR: Slack returned non-200 code\n")
		}
	}

	return nil
}

func main() {
	lambda.Start(handler)
}