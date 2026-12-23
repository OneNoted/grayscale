<div align="center">

<img src="assets/icon.svg" width="88" height="88" alt="">

# Grayscale

A native Tailscale app for Linux, written in [Blood](https://github.com/anomalyco/blood).

[![CI](https://github.com/OneNoted/grayscale/actions/workflows/ci.yml/badge.svg)](https://github.com/OneNoted/grayscale/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/OneNoted/grayscale?color=89b4fa&label=release)](https://github.com/OneNoted/grayscale/releases/latest)
[![MIT license](https://img.shields.io/badge/license-MIT-89b4fa)](LICENSE)

[Install](#install) · [Try it safely](#try-it-without-touching-your-network) · [What it touches](#what-it-touches) · [Development](docs/development.md)

</div>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/pictures/overview-light.png">
  <img src="docs/pictures/overview.png" alt="The overview, with live traffic, recent devices, this device's addresses and the exit node in use">
</picture>

Tailscale on Linux comes with a command line. Grayscale puts the same controls in a window. It draws on the GPU, starts without a browser engine and talks straight to the Tailscale service on your computer.

## What you can do

- **Connect and disconnect** with one switch that is always in reach. If the Tailscale service is off, Grayscale offers to start it.
- **Find a device** by name, owner, tag or address. Copy its addresses, ping it, send it a file or open it in the admin console.
- **Choose an exit node** by country or device. Ping them all to see which is closest, and undo a choice.
- **Send and receive files** with Taildrop. Saving never overwrites a file you already have.
- **Share an app, a folder or a note** with your tailnet. Making one public asks first and lists what else becomes public with it.
- **Check your network** and read what each result means for your speed.
- **Switch accounts** and change the Tailscale settings of this device.

<table>
  <tr>
    <td width="50%"><img src="docs/pictures/devices.png" alt="Devices, with a searchable list and the details of one device"></td>
    <td width="50%"><img src="docs/pictures/exit-nodes.png" alt="Exit nodes, grouped by country"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/files.png" alt="Files waiting to be saved, and devices to send to"></td>
    <td><img src="docs/pictures/share.png" alt="The form for sharing an app, a folder or a note"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/network.png" alt="The network check, with each result explained"></td>
    <td><img src="docs/pictures/palette.png" alt="The command palette"></td>
  </tr>
</table>

The devices and people in these pictures are made up.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/OneNoted/grayscale/main/install.sh | sh
```

This downloads the [latest release](https://github.com/OneNoted/grayscale/releases/latest), checks its SHA-256 digest, puts it in `~/.local` and adds it to your app launcher. It doesn't use root. If your system is missing a library, it tells you which packages to install. Run it again to update. [Read the script](install.sh) first if you like.

You need Linux on x86-64 with glibc 2.38 or newer, [Tailscale](https://tailscale.com/download/linux) and a Vulkan driver. Ubuntu 24.04, Fedora 39 and Arch are new enough.

Tailscale only takes orders from its operator. If Grayscale says it needs permission, run this once:

```sh
sudo tailscale set --operator=$USER
```

### Build it yourself

You need [mise](https://mise.jdx.dev), Blood 0.0.19 and the libraries listed in [development](docs/development.md). This also works on ARM, where nobody has tried it yet.

```sh
git clone https://github.com/OneNoted/grayscale && cd grayscale
mise trust
mise run install
```

### Remove it

```sh
rm -r ~/.local/lib/grayscale ~/.config/grayscale
rm ~/.local/bin/grayscale ~/.local/share/applications/grayscale.desktop
rm ~/.local/share/icons/hicolor/scalable/apps/grayscale.svg
```

## Try it without touching your network

Grayscale comes with a pretend Tailscale that has its own devices, files and accounts. Every button works and nothing real changes. Links still open in your real browser.

```sh
mise run dev && mise run faked
dist/faked --socket /tmp/pretend.sock &
dist/grayscale-dev --socket /tmp/pretend.sock --netcheck dist/faked
```

## Keyboard

<kbd>Ctrl</kbd> <kbd>K</kbd> finds any device, screen or action. <kbd>Ctrl</kbd> <kbd>1</kbd> to <kbd>Ctrl</kbd> <kbd>8</kbd> switch screens, <kbd>Ctrl</kbd> <kbd>F</kbd> searches devices and <kbd>Ctrl</kbd> <kbd>/</kbd> lists the rest. Every control works without a mouse.

## What it touches

- Grayscale talks to the Tailscale service through its local socket, `/var/run/tailscale/tailscaled.sock`. It makes no network requests of its own and collects nothing.
- It keeps your theme, motion and download folder choices in `~/.config/grayscale`.
- It runs four other programs when it needs them: `tailscale netcheck` for the network check, `systemctl` when you press Start Tailscale, `busctl` to read your desktop's theme, and `gio` or `xdg-open` to open links and files.

## Good to know

- Removing or approving devices happens in Tailscale's admin console. Grayscale links to the right page.
- Screen readers can't read the app, because Blood's interface library doesn't support them on Linux yet.
- You can't drop files on the window yet. Use the file picker.
- Blood is pre-alpha. Grayscale pins the exact version of everything it builds with.

## How it's made

The whole app is Blood, from the socket to the last pixel of each icon. It declares one C function of its own, the call that wakes the window when news arrives. Each screen is a state, its messages, an update and a drawing. The tests run against the pretend Tailscale over a real socket, and never against yours.

[Development](docs/development.md) has the map, the commands and how to add a screen. Bug reports and pull requests are welcome.

## License

[MIT](LICENSE). The [licenses](licenses) folder covers what Grayscale ships with: Blood, wgpu-native and Notes Sans. Grayscale is an independent project. It isn't made or endorsed by Tailscale Inc.
