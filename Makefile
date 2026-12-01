VER=$(shell git describe --tags --always --dirty)
GO=$(shell which go)
GOOPTS=-trimpath -mod=readonly -ldflags "-X main.version=$(VER:v%=%) -s -w -buildid="
GOINSTALL=$(GO) install
GOMOD=$(GO) mod
GOFMT=$(GO) fmt
GOTEST=$(GO) test $(GOOPTS)
GOBUILD=$(GO) build $(GOOPTS)

.PHONY: all
all:
	@$(MAKE) format
	@$(MAKE) build
	@$(MAKE) license

.PHONY: clean
clean:
	@rm -rf bin

.PHONY: license
license: dir
	@cp NOTICE bin/NOTICE
	@cp LICENSE bin/LICENSE
	go-licenses save . --ignore github.com/CHTJonas/go-lg --save_path bin/licenses
	(cd bin/licenses && zip -r ../third-party-licenses.zip . -i **/LICENSE **/LICENSE.* **/NOTICE **/NOTICE.* **/COPYING **/COPYING.*)
	@rm -rf bin/licenses

.PHONY: dir
dir:
	@if [ ! -d bin ]; then mkdir -p bin; fi

.PHONY: mod
mod:
	$(GOMOD) download
	$(GOINSTALL) github.com/google/go-licenses@latest

.PHONY: format
format:
	$(GOFMT) ./...

.PHONY: test
test:
	$(GOTEST) -race -cover ./...

.PHONY: build/linux/mips64
build/linux/mips64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=linux
	@export GOARCH=mips64
	$(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-mips64 *.go

.PHONY: build/linux/armv7
build/linux/armv7: dir mod
	@export CGO_ENABLED=0
	@export GOOS=linux
	@export GOARCH=arm
	@export GOARM=7
	$(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-armv7 *.go

.PHONY: build/linux/arm64
build/linux/arm64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=linux
	@export GOARCH=arm64
	$(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-arm64 *.go

.PHONY: build/linux/386
build/linux/386: dir mod
	@export CGO_ENABLED=0
	@export GOOS=linux
	@export GOARCH=386
	$(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-386 *.go

.PHONY: build/linux/amd64
build/linux/amd64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=linux
	@export GOARCH=amd64
	$(GOBUILD) -o bin/uptime-mon-linux-$(VER:v%=%)-amd64 *.go

.PHONY: build/linux
build/linux: build/linux/mips64 build/linux/armv7 build/linux/arm64 build/linux/386 build/linux/amd64

.PHONY: build/freebsd/armv7
build/freebsd/armv7: dir mod
	@export CGO_ENABLED=0
	@export GOOS=freebsd
	@export GOARCH=arm
	@export GOARM=7
	$(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-armv7 *.go

.PHONY: build/freebsd/arm64
build/freebsd/arm64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=freebsd
	@export GOARCH=arm64
	$(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-arm64 *.go

.PHONY: build/freebsd/386
build/freebsd/386: dir mod
	@export CGO_ENABLED=0
	@export GOOS=freebsd
	@export GOARCH=386
	$(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-386 *.go

.PHONY: build/freebsd/amd64
build/freebsd/amd64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=freebsd
	@export GOARCH=amd64
	$(GOBUILD) -o bin/uptime-mon-freebsd-$(VER:v%=%)-amd64 *.go

.PHONY: build/freebsd
build/freebsd: build/freebsd/armv7 build/freebsd/arm64 build/freebsd/386 build/freebsd/amd64

.PHONY: build/openbsd/armv7
build/openbsd/armv7: dir mod
	@export CGO_ENABLED=0
	@export GOOS=openbsd
	@export GOARCH=arm
	@export GOARM=7
	$(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-armv7 *.go

.PHONY: build/openbsd/arm64
build/openbsd/arm64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=openbsd
	@export GOARCH=arm64
	$(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-arm64 *.go

.PHONY: build/openbsd/386
build/openbsd/386: dir mod
	@export CGO_ENABLED=0
	@export GOOS=openbsd
	@export GOARCH=386
	$(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-386 *.go

.PHONY: build/openbsd/amd64
build/openbsd/amd64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=openbsd
	@export GOARCH=amd64
	$(GOBUILD) -o bin/uptime-mon-openbsd-$(VER:v%=%)-amd64 *.go

.PHONY: build/openbsd
build/openbsd: build/openbsd/armv7 build/openbsd/arm64 build/openbsd/386 build/openbsd/amd64

.PHONY: build/darwin/arm64
build/darwin/arm64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=darwin
	@export GOARCH=arm64
	$(GOBUILD) -o bin/uptime-mon-darwin-$(VER:v%=%)-arm64 *.go

.PHONY: build/darwin/amd64
build/darwin/amd64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=darwin
	@export GOARCH=amd64
	$(GOBUILD) -o bin/uptime-mon-darwin-$(VER:v%=%)-amd64 *.go

.PHONY: build/darwin
build/darwin: build/darwin/arm64 build/darwin/amd64

.PHONY: build/windows/386
build/windows/386: dir mod
	@export CGO_ENABLED=0
	@export GOOS=windows
	@export GOARCH=386
	$(GOBUILD) -o bin/uptime-mon-windows-$(VER:v%=%)-386 *.go

.PHONY: build/windows/amd64
build/windows/amd64: dir mod
	@export CGO_ENABLED=0
	@export GOOS=windows
	@export GOARCH=amd64
	$(GOBUILD) -o bin/uptime-mon-windows-$(VER:v%=%)-amd64 *.go

.PHONY: build/windows
build/windows: build/windows/386 build/windows/amd64

.PHONY: build
build: build/linux build/freebsd build/openbsd build/darwin build/windows
