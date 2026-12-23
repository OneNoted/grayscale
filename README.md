<div align="center">

<img src="assets/icon.svg" width="88" height="88" alt="">

# Grayscale

A native Tailscale app for Linux, written in [Blood](https://github.com/anomalyco/blood).

[![CI](https://github.com/OneNoted/grayscale/actions/workflows/ci.yml/badge.svg)](https://github.com/OneNoted/grayscale/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/OneNoted/grayscale?color=89b4fa&label=release)](https://github.com/OneNoted/grayscale/releases/latest)
[![MIT license](https://img.shields.io/badge/license-MIT-89b4fa)](LICENSE)

[Install](#install) · [How light it is](#how-light-it-is) · [Try it safely](#try-it-without-touching-your-network) · [What it touches](#what-it-touches) · [Development](docs/development.md)

</div>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/pictures/overview-light.png">
  <img src="docs/pictures/overview.png" alt="The overview, with four things worth a look, live traffic, this device and the devices that are busy">
</picture>

Tailscale on Linux comes with a command line. Grayscale puts it in one calm window, tells you when something needs a look, and stays out of the way. It draws on the GPU, uses no browser engine and talks straight to the Tailscale service on your computer.

## What you can do

- **Change where your internet goes** from any screen with <kbd>Ctrl</kbd> <kbd>E</kbd>. Your own exit nodes come first, then Mullvad by country and city. Automatic picks the closest.
- **See what is open to the internet.** Exposure lists Funnel pages, tunnels, shared folders and open ports by who can reach them. Make a public page private with one click.
- **Hear about what matters.** A new device, a page that became public, a key that is about to expire, a folder with private files in it. Each has something to do about it, and “That’s fine” if it is.
- **Send and receive files** with Taildrop. Look at a picture or a text before you save it. Saving never overwrites a file you already have.
- **Open the folders your devices share** with Taildrive, with a photo grid, a viewer and coloured code. Share one of yours, with a warning if it holds something private.
- **Share an app, a folder or a note** by typing it. Grayscale says what it understood and where it will open before you press Share. Making something public asks first and lists what else becomes public with it.
- **Find a device** by name, owner or address. Copy its addresses, ping it, send it a file or open a terminal on it.
- **Check your network** and read what each result means for your speed.
- **Search for anything** with <kbd>Ctrl</kbd> <kbd>K</kbd>: a device, a place, a screen or an action. <kbd>Ctrl</kbd> <kbd>/</kbd> lists the other shortcuts.

<table>
  <tr>
    <td width="50%"><img src="docs/pictures/exit-nodes.png" alt="Exit nodes, with your own first and Mullvad by country"></td>
    <td width="50%"><img src="docs/pictures/exposure.png" alt="Exposure, with everything this computer shares grouped by who can reach it"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/folders.png" alt="A shared folder on another device, with its pictures in a grid"></td>
    <td><img src="docs/pictures/devices.png" alt="Devices, with the details of one device beside the list"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/services.png" alt="Services, with one field that understands a port, an address, a folder or text"></td>
    <td><img src="docs/pictures/network.png" alt="The network check, with a verdict and each result in one line"></td>
  </tr>
</table>

The devices and people in these pictures are made up.

### It wears your desktop

Grayscale takes its colours from your [Omarchy](https://omarchy.org) theme or KDE colour scheme and follows when you change it. On other desktops it follows light, dark and your accent colour. A warning always looks like a warning.

<img src="docs/pictures/themes.png" alt="The same overview in four desktop themes">

### It can stay out of sight

Close the window and Grayscale can keep running to tell you when a file arrives, a device comes online or your exit node stops working. Click one to go to the right place. Each kind has its own switch. Staying around and starting when you log in are off until you turn them on, and <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>W</kbd> quits for good.

## How light it is

| | |
| --- | --- |
| Download | 5 MB |
| Program | One file of 10 MB, with everything it draws with inside |
| Start | About 0.2 seconds to the first picture |
| Processor, nothing moving | 0.2 % of one core |
| Processor, live traffic graph | 1.2 % of one core |
| Processor, no window | 0.05 % of one core |
| Memory of its own | 23 MB, or 3 MB when it starts without a window |

Motion runs at the full rate of your display, and nothing is drawn while nothing moves. Without a window it holds no graphics memory at all.

These are measurements of 0.2 on a desktop with a Ryzen processor and AMD graphics, against the pretend Tailscale below. Counting its part of the graphics libraries your desktop already uses, memory is 45 to 60 MB. NVIDIA's driver keeps more for every program that draws with it, which makes it 43 MB of its own and 75 MB in all. The first start after an update takes about 130 MB, because the driver then prepares what it draws with, and the next start is back to normal. A system monitor may show more, since many count shared libraries in full for every program. Measure it yourself with `mise run measure`.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/OneNoted/grayscale/main/install.sh | sh
```

This downloads the [latest release](https://github.com/OneNoted/grayscale/releases/latest), checks its SHA-256 digest, puts it in `~/.local` and adds it to your app launcher. It doesn't use root. If your system is missing a library, it tells you which packages to install. Run it again to update. [Read the script](install.sh) first if you like.

On Arch, you can also install [grayscale-bin](https://aur.archlinux.org/packages/grayscale-bin) from the AUR.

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
rm -f ~/.config/autostart/grayscale.desktop
```

## Try it without touching your network

Grayscale comes with a pretend Tailscale that has its own devices, files and accounts. Every button works and nothing real changes. Links still open in your real browser.

```sh
mise run dev && mise run faked
dist/faked --socket /tmp/pretend.sock &
dist/grayscale-dev --socket /tmp/pretend.sock --netcheck dist/faked
```

## What it touches

- Grayscale talks to the Tailscale service through its local socket, `/var/run/tailscale/tailscaled.sock`. When you open shared folders it also asks Tailscale's folder server, at `100.100.100.100`. It makes no other network requests and collects nothing.
- It reads `/proc` to list the ports and tunnels that are open on this computer. The list never leaves the app.
- It keeps your choices in `~/.config/grayscale`. “Start when I log in” adds one file to `~/.config/autostart`. While it runs, a small socket in `$XDG_RUNTIME_DIR` keeps a second copy from starting.
- It runs other programs when it needs them: `tailscale netcheck` for the network check, `systemctl` when you press Start Tailscale, `busctl` for notifications and to read your desktop's look, `gio` or `xdg-open` to open links and files, and your terminal with `ssh` when you ask for one.

## Good to know

- Removing or approving devices happens in Tailscale's admin console. Grayscale links to the right page.
- Screen readers can't read the app, because Blood's interface library doesn't support them on Linux yet.
- You can't drop files on the window yet. Use the file picker.
- Tab skips controls below the visible part of a long page until [anomalyco/blood#2242](https://github.com/anomalyco/blood/issues/2242) is solved. Scroll to them first.
- Tailscale doesn't tell whether other devices share something with the internet, so Exposure only speaks for this one.
- Blood is pre-alpha. Grayscale pins the exact version of everything it builds with.

## How it's made

The whole app is Blood, from the socket to the last pixel of each icon. It declares two C functions of its own, one that wakes the window when news arrives and one that gives freed memory back sooner. Each screen is a state, its messages, an update and a drawing. The tests run against the pretend Tailscale over a real socket, and never against yours.

[Development](docs/development.md) has the map, the commands and how to add a screen. Bug reports and pull requests are welcome.

## License

[MIT](LICENSE). The [licenses](licenses) folder covers what Grayscale ships with: Blood, wgpu-native and Notes Sans. Grayscale is an independent project. It isn't made or endorsed by Tailscale Inc.
