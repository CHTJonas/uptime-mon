package main

import (
	"fmt"
	"os"
	"sync/atomic"

	"github.com/spf13/viper"
)

var config *atomic.Value

type Config struct {
	slackWebhook string
	tests        []*Test
}

func init() {
	fmt.Println("Uptime Monitor", version, "started")
	configFromFile, err := loadConfig()
	if err != nil {
		fmt.Println("Dying")
		os.Exit(125)
	}
	config = new(atomic.Value)
	config.Store(configFromFile)
}

func getConfig() *Config {
	return config.Load().(*Config)
}

func readConfig() error {
	viper.SetConfigName("config")
	viper.SetConfigType("yaml")
	viper.AddConfigPath("/etc/uptime-mon/")
	viper.AddConfigPath("$HOME/.config/uptime-mon/")
	viper.AddConfigPath(".")
	err := viper.ReadInConfig()
	if err != nil {
		fmt.Println("Failed to read config file:", err)
	}
	return err
}

func loadConfig() (*Config, error) {
	if err := readConfig(); err != nil {
		return nil, err
	}
	settingsInConfig := viper.GetStringMapString("settings")
	testsInConfig := viper.Get("tests").([]interface{})
	size := len(testsInConfig)
	c := &Config{}
	c.slackWebhook = settingsInConfig["slack-webhook"]
	c.tests = make([]*Test, size)
	for i, t := range testsInConfig {
		c.tests[i] = NewTest(t.(map[interface{}]interface{}))
	}
	fmt.Println("Found", size, "tests in config file")
	return c, nil
}
