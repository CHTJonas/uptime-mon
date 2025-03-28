package main

import (
	"context"
	"fmt"
	"time"

	"github.com/cenkalti/backoff/v5"
	"github.com/slack-go/slack"
)

func getMessage(verb, name string, err error) string {
	timeStr := time.Now().UTC().Format("2006-01-02 15:04:05")
	if err == nil {
		return fmt.Sprintf("Test %s @ %s\n%s", verb, timeStr, name)
	}
	return fmt.Sprintf("Test %s @ %s\n%s: %s", verb, timeStr, name, err)
}

func notifyRetry(msg string) error {
	operation := func() (string, error) {
		err := notify(msg)
		if err != nil {
			fmt.Println("error sending Slack notification:", err)
			return "", err
		}
		debugPrintLn("successfully sent Slack notification")
		return "", nil
	}
	strat := backoff.WithBackOff(&backoff.ExponentialBackOff{
		InitialInterval:     3 * time.Second,
		RandomizationFactor: 0.5,
		Multiplier:          1.5,
		MaxInterval:         48 * time.Hour,
	})
	_, err := backoff.Retry(context.TODO(), operation, strat)
	return err
}

func notify(msg string) error {
	hookURL := getConfig().slackWebhook
	return slack.PostWebhook(hookURL, &slack.WebhookMessage{
		Text: msg,
	})
}
