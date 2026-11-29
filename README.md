# Build Service: Binary
⛏ Repository for building customized multi-arch binaries.

Used to generate multi-architecture executable binaries for multiple platforms.

## Offloaded binaries
This is a list of binaries having compilation offloaded elsewhere.
### Caddy
- [Linux `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-offload/caddy-linux-amd64.br)
- [Linux `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-offload/caddy-linux-arm64.br)
- [Windows `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-offload/caddy-windows-amd64.exe.br)
- [Windows `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-offload/caddy-windows-arm64.exe.br)

## Compiled binaries
### `libsdl3-dev`
The feature set matches the development package in Debian stable, with PipeWire and Wayland `libdecor` support explicitly removed. Static versions included as well.
- [Linux glibc `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-libsdl3/libsdl3-amd64-linux-gnu.zip)
- [Linux glibc `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-libsdl3/libsdl3-arm64-linux-gnu.zip)

### S-MU2000
If the title bar doesn't show up, ask GNOME Shell to support server-side decorations ;)

- Standalone GUI application
  - [Linux glibc `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-s-mu2000/smu2000-gui-amd64-linux-gnu.zip)
  - [Linux glibc `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-s-mu2000/smu2000-gui-arm64-linux-gnu.zip)
- VST3 and CLAP plugins
  - [Linux glibc `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-s-mu2000/smu2000-plugins-amd64-linux-gnu.zip)
  - [Linux glibc `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-s-mu2000/smu2000-plugins-arm64-linux-gnu.zip)

### Txiki.js
FFI support is currently absent.
- [Linux glibc `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-txiki/tjs-amd64-linux-gnu.br)
- [Linux musl `amd64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-txiki/tjs-amd64-linux-musl.br)
- [Linux glibc `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-txiki/tjs-arm64-linux-gnu.br)
- [Linux musl `arm64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-txiki/tjs-arm64-linux-musl.br)
- [Linux glibc `riscv64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-txiki/tjs-riscv64-linux-gnu.br)
- [Linux musl `riscv64`](https://github.com/ltgcgo/build-service-bin/releases/download/build-txiki/tjs-riscv64-linux-musl.br)