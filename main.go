package main

import (
	"fmt"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"
)

var version = "dev"

func main() {
	go testLoop()

	go func() {
		reload := make(chan os.Signal, 1)
		signal.Notify(reload, syscall.SIGHUP)
		for range reload {
			fmt.Println("Received SIGHUP: reloading config")
			configFromFile, err := loadConfig()
			if err != nil {
				fmt.Println("New config could not loaded - continuing to use existing config")
			} else {
				config.Store(configFromFile)
			}
		}
	}()

	defer func() {
		fmt.Println("So long, and thanks for all the fish")
	}()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT)
	signal.Notify(quit, syscall.SIGTERM)
	<-quit
}

func testLoop() {
	i := 0
	for {
		c := getConfig()
		offset := float64(15) / float64(len(c.tests))
		duration := time.Duration(offset * float64(time.Second))
		if i >= len(c.tests) {
			i = 0
		}
		go func(t *Test) {
			err := t.Run()
			if err != nil {
				if strings.Contains(err.Error(), "Client.Timeout") {
					err = fmt.Errorf("response time was greater than %d milliseconds", t.MaxResponseTime)
				}
				debugPrintf("Test failed: %s: %s\n", t.Name, err)
				if t.ShouldNotify() && !t.notified {
					msg := getMessage("failed", t.Name, err)
					go notifyRetry(msg)
					t.notified = true
				}
			} else {
				debugPrintLn("Test successful:", t.Name)
				if t.notified {
					msg := getMessage("recovered", t.Name, nil)
					go notifyRetry(msg)
					t.notified = false
				}
			}
		}(c.tests[i])
		time.Sleep(duration)
		i++
	}
}
