package main

import (
	"context"
	"encoding/json"
	"fmt"
	"os"

	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go/aws"
	"github.com/aws/aws-sdk-go/aws/session"
	"github.com/aws/aws-sdk-go/service/sqs"
)

type Event struct {
	Body string `json:"body"`
}

func handler(ctx context.Context, event Event) (string, error) {
	// 環境変数から SQS URL を取得
	queueURL := os.Getenv("SQS_AUTH_QUEUE_URL")
	if queueURL == "" {
		fmt.Println("ERROR: SQS_AUTH_QUEUE_URL not set")
		return "", fmt.Errorf("SQS_AUTH_QUEUE_URL not set")
	}
	fmt.Println("INFO: Using SQS URL:", queueURL)

	// JSONパース
	var message map[string]string
	err := json.Unmarshal([]byte(event.Body), &message)
	if err != nil {
		fmt.Println("ERROR: Failed to parse JSON:", err)
		return "", err
	}
	fmt.Println("INFO: Parsed message:", message)

	// AWS SDK セッション作成
	sess := session.Must(session.NewSession())
	svc := sqs.New(sess)

	// メッセージ送信
	bodyBytes, _ := json.Marshal(message)
	sendOutput, err := svc.SendMessage(&sqs.SendMessageInput{
		QueueUrl:    aws.String(queueURL),
		MessageBody: aws.String(string(bodyBytes)),
	})
	if err != nil {
		fmt.Println("ERROR: Failed to send message:", err)
		return "", err
	}

	fmt.Println("INFO: Message sent successfully. MessageId:", *sendOutput.MessageId)
	return "ok", nil
}

func main() {
	lambda.Start(handler)
}