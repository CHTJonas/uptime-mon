VER:=$(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
GO?=go
GOBIN:=$(or $(shell $(GO) env GOBIN), $(shell $(GO) env GOPATH)/bin)
GOOPTS=-trimpath -mod=readonly -ldflags "-X main.version=$(VER:v%=%) -s -w -buildid="
GOINSTALL=$(GO) install
GOMOD=$(GO) mod
GOFMT=$(GO) fmt
GOTEST=$(GO) test $(GOOPTS)
GOBUILD=$(GO) build $(GOOPTS)
GOLICENSES=$(GOBIN)/go-licenses
GOLICENSES_VER=v1.6.0

.PHONY: all
all:
	@$(MAKE) format
	@$(MAKE) build
	@$(MAKE) license

.PHONY: dir
dir:
	@mkdir -p bin

.PHONY: mod
mod:
	$(GOMOD) download

.PHONY: tools
tools:
	$(GOINSTALL) github.com/google/go-licenses@$(GOLICENSES_VER)

.PHONY: format
format:
	$(GOFMT) ./...

.PHONY: test
test:
	$(GOTEST) -race -cover ./...

.PHONY: license
license: dir mod tools
	@cp NOTICE bin/NOTICE
	@cp LICENSE bin/LICENSE
	@rm -rf bin/licenses bin/third-party-licenses.zip
	$(GOLICENSES) save . --ignore github.com/CHTJonas/uptime-mon --save_path bin/licenses
	(cd bin/licenses && zip -r ../third-party-licenses.zip . -i '*/LICENSE' '*/LICENSE.*' '*/NOTICE' '*/NOTICE.*' '*/COPYING' '*/COPYING.*')
	@rm -rf bin/licenses

.PHONY: clean
clean:
	@rm -rf bin

.PHONY: build/linux/mips64
build/linux/mips64: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=mips64 $(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-mips64 *.go

.PHONY: build/linux/armv7
build/linux/armv7: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=arm GOARM=7 $(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-armv7 *.go

.PHONY: build/linux/arm64
build/linux/arm64: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=arm64 $(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-arm64 *.go

.PHONY: build/linux/386
build/linux/386: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=386 $(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-386 *.go

.PHONY: build/linux/amd64
build/linux/amd64: dir mod
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 $(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-amd64 *.go

.PHONY: build/linux
build/linux: build/linux/mips64 build/linux/armv7 build/linux/arm64 build/linux/386 build/linux/amd64

.PHONY: build/freebsd/armv7
build/freebsd/armv7: dir mod
	CGO_ENABLED=0 GOOS=freebsd GOARCH=arm GOARM=7 $(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-armv7 *.go

.PHONY: build/freebsd/arm64
build/freebsd/arm64: dir mod
	CGO_ENABLED=0 GOOS=freebsd GOARCH=arm64 $(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-arm64 *.go

.PHONY: build/freebsd/386
build/freebsd/386: dir mod
	CGO_ENABLED=0 GOOS=freebsd GOARCH=386 $(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-386 *.go

.PHONY: build/freebsd/amd64
build/freebsd/amd64: dir mod
	CGO_ENABLED=0 GOOS=freebsd GOARCH=amd64 $(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-amd64 *.go

.PHONY: build/freebsd
build/freebsd: build/freebsd/armv7 build/freebsd/arm64 build/freebsd/386 build/freebsd/amd64

.PHONY: build/openbsd/armv7
build/openbsd/armv7: dir mod
	CGO_ENABLED=0 GOOS=openbsd GOARCH=arm GOARM=7 $(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-armv7 *.go

.PHONY: build/openbsd/arm64
build/openbsd/arm64: dir mod
	CGO_ENABLED=0 GOOS=openbsd GOARCH=arm64 $(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-arm64 *.go

.PHONY: build/openbsd/386
build/openbsd/386: dir mod
	CGO_ENABLED=0 GOOS=openbsd GOARCH=386 $(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-386 *.go

.PHONY: build/openbsd/amd64
build/openbsd/amd64: dir mod
	CGO_ENABLED=0 GOOS=openbsd GOARCH=amd64 $(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-amd64 *.go

.PHONY: build/openbsd
build/openbsd: build/openbsd/armv7 build/openbsd/arm64 build/openbsd/386 build/openbsd/amd64

.PHONY: build/darwin/arm64
build/darwin/arm64: dir mod
	CGO_ENABLED=0 GOOS=darwin GOARCH=arm64 $(GOBUILD) -o bin/uptime-mon-darwin-$(VER:v%=%)-arm64 *.go

.PHONY: build/darwin/amd64
build/darwin/amd64: dir mod
	CGO_ENABLED=0 GOOS=darwin GOARCH=amd64 $(GOBUILD) -o bin/uptime-mon-darwin-$(VER:v%=%)-amd64 *.go

.PHONY: build/darwin
build/darwin: build/darwin/arm64 build/darwin/amd64

.PHONY: build/windows/386
build/windows/386: dir mod
	CGO_ENABLED=0 GOOS=windows GOARCH=386 $(GOBUILD) -o bin/uptime-mon-windows-$(VER:v%=%)-386.exe *.go

.PHONY: build/windows/amd64
build/windows/amd64: dir mod
	CGO_ENABLED=0 GOOS=windows GOARCH=amd64 $(GOBUILD) -o bin/uptime-mon-windows-$(VER:v%=%)-amd64.exe *.go

.PHONY: build/windows
build/windows: build/windows/386 build/windows/amd64

.PHONY: build
build: build/linux build/freebsd build/openbsd build/darwin build/windows
