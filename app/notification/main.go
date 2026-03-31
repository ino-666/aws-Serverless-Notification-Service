package main

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"os"

	"github.com/aws/aws-lambda-go/lambda"
)

type Event struct {
	Body string `json:"body"`
}

func handler(ctx context.Context, event Event) (string, error) {

	slackWebhook := os.Getenv("SLACK_WEBHOOK_URL")

	var req map[string]string

	err := json.Unmarshal([]byte(event.Body), &req)
	if err != nil {
		return "", err
	}

	text := "📩 新しいフォーム回答\n\n"

	for k, v := range req {
		text += fmt.Sprintf("%s: %s\n", k, v)
	}

	body, _ := json.Marshal(map[string]string{
		"text": text,
	})

	_, err = http.Post(slackWebhook, "application/json", bytes.NewBuffer(body))
	if err != nil {
		return "", err
	}

	return "ok", nil
}

func main() {
	lambda.Start(handler)
}