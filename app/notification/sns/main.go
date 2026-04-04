package main

import (
	"context"
	"fmt"
	"os"

	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go/aws"
	"github.com/aws/aws-sdk-go/aws/session"
	"github.com/aws/aws-sdk-go/service/sns"
	"github.com/aws/aws-lambda-go/events"
)

func handler(ctx context.Context, event events.SQSEvent) error {
	topicArn := os.Getenv("SNS_TOPIC_ARN")
	if topicArn == "" {
		return fmt.Errorf("SNS_TOPIC_ARN not set")
	}

	sess := session.Must(session.NewSession())
	svc := sns.New(sess)

	for _, record := range event.Records {
		fmt.Println("INFO: Received message:", record.Body)

		// そのままSNSに流す（必要なら整形）
		_, err := svc.Publish(&sns.PublishInput{
			TopicArn: aws.String(topicArn),
			Message:  aws.String(record.Body),
		})
		if err != nil {
			fmt.Println("ERROR: Failed to publish:", err)
			return err
		}
	}

	return nil
}

func main() {
	lambda.Start(handler)
}