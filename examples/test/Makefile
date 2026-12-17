
NU_IMAGE ?= ghcr.io/nushell/nushell:0.117.0-bookworm

all: clean build test

build:
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -C ../nu_plugin_bbolt -o ../test/
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -C ../nu_plugin_encex -o ../test/
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -C ../nu_plugin_npt -o ../test/

test:
	podman run --rm \
		-v "$(PWD):/work" \
		-w /work \
		$(NU_IMAGE) \
		--no-config-file \
		--plugins '[/work/nu_plugin_bbolt]' \
		/work/test_boltval.nu

	podman run --rm \
		-v "$(PWD):/work" \
		-w /work \
		$(NU_IMAGE) \
		--no-config-file \
		--plugins '[/work/nu_plugin_encex]' \
		/work/test_encex.nu

	podman run --rm \
		-e NPT_LOG_PATH=/work/logs/ \
		-v "$(PWD):/work" \
		-w /work \
		$(NU_IMAGE) \
		--no-config-file \
		--plugins '[/work/nu_plugin_npt]' \
		/work/test_npt.nu

clean:
	rm -f ./nu_plugin_bbolt
	rm -f ./nu_plugin_encex
	rm -f ./nu_plugin_npt

.PHONY: all build test clean
