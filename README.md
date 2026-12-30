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
  <img src="docs/pictures/overview.png" alt="Overview with a key expiry warning, live traffic, active connections, other online devices and shared services">
</picture>

Tailscale on Linux comes with a command line. Grayscale puts it in one calm window, tells you when something needs a look, and stays out of the way. It draws on the GPU, uses no browser engine and talks straight to the Tailscale service on your computer.

## What you can do

- **See who’s online.** Click the count in Overview to open Devices, or click your address to copy it. Move along the traffic graph with the pointer or the arrow keys to read earlier speeds.
- **Choose an exit node** with <kbd>Ctrl</kbd> <kbd>E</kbd> from any screen. Set local network access before you connect. On the map, click a dot to find a Mullvad city, then choose its row to use it. If your exit node goes offline, Overview lets you switch servers or stop using the node.
- **Know what this computer shares and who can reach it.** Services shows each share by the title of its page, the program and the folder it runs in, and says “Nothing here is public” only when it could check everything. In a tall, wide window, search shares, ports, folders and tailnet services together with Ctrl F. Open Review to choose inactive addresses. Check each address and its target before you stop sharing. Undo brings them back.
- **Share an app, a folder or a note** by typing it, or a running app with one click. Making something public asks first and lists what else becomes public with it.
- **Hear about what matters.** A new device, a page that became public, a key that is about to expire, a folder with private files in it. Each has something to do about it, and “That’s fine” if it is.
- **Send and receive files** with Taildrop. Search for the recipient by device, owner or tag. Check the files you want to save or save them all. Saving never overwrites a file you already have.
- **Open shared folders** with Taildrive. Switch between filenames and a photo grid without losing your place. Preview pictures, text and code. Share one of yours, with a warning if it holds something private.
- **Find a device** by name, tag, owner or address. Click its address to copy it. Move with the arrow keys and press <kbd>Enter</kbd> for details. Right-click a row or use its menu to send a file, ping the device or open a terminal. Wide windows show live traffic in the directory. Switch to Traffic to compare rates or totals.
- **Find slow connections.** Network shows the longest delays first. Choose Direct or Relayed to narrow the list. On the map, devices with less delay are closer to the centre.
- **Set up Tailscale without commands:** DNS, shared networks, SSH, relaying, app connectors, or this computer as an exit node.
- **Press <kbd>Ctrl</kbd> <kbd>K</kbd>** to copy your IP, find a device by address, send files or change a setting. Type `lan` and press <kbd>Enter</kbd> to turn local network access on or off without leaving the page. <kbd>Ctrl</kbd> <kbd>/</kbd> lists the other shortcuts.

<table>
  <tr>
    <td width="50%"><img src="docs/pictures/exit-nodes.png" alt="Exit nodes, with every Mullvad city on a map of the world and how far away it is"></td>
    <td width="50%"><img src="docs/pictures/devices.png" alt="Device names, owners, addresses and connections, with the addresses and actions for attic-nas beside the list"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/services.png" alt="Services with four running shares, eight inactive addresses to review and the audiences that can reach this computer"></td>
    <td><img src="docs/pictures/files.png" alt="Files with checkboxes for arrivals, devices to send to and shared folders"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/network.png" alt="Active connections in order of delay, with the network map, checks and relays"></td>
    <td><img src="docs/pictures/folders.png" alt="A shared folder on another device, with its photos in a grid"></td>
  </tr>
  <tr>
    <td><img src="docs/pictures/settings.png" alt="Settings with connection, exit nodes and sharing beside notifications and appearance"></td>
    <td><img src="docs/pictures/accounts.png" alt="Accounts with the current profile, other accounts and this computer’s sign-out date"></td>
  </tr>
</table>

The devices and people in these pictures are made up.

Grayscale fits in a 360 × 480 window. In a narrow window the connection switch, exit node and search move to the top. Press <kbd>Ctrl</kbd> <kbd>B</kbd> to see all the screens, or to fold the sidebar in a wide window. If you have a device open, <kbd>Esc</kbd> takes you back to its row with your search and filters intact.

In Settings, search for “printer” or “LAN” and press <kbd>Enter</kbd> to reach Local network access. Point at a setting or move to it with <kbd>Tab</kbd> to read its explanation. In Accounts, choose another profile to switch to it. Its menu lets you remove it from this computer.

### It wears your desktop

Grayscale takes its colours from your [Omarchy](https://omarchy.org) theme or KDE colour scheme and follows when you change it. On other desktops it follows light, dark and your accent colour. A warning always looks like a warning.

<img src="docs/pictures/themes.png" alt="The same overview in four desktop themes">

### It can stay out of sight

Close the window and Grayscale can keep running to tell you when a file arrives, a device comes online or your exit node stops working. Click one to go to the right place. Each kind has its own switch. Staying around and starting when you log in are off until you turn them on, and <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>W</kbd> quits for good.

## How light it is

| | |
| --- | --- |
| Download | 5 MB |
| Program | One file of 11 MB, with everything it draws with inside |
| Start | About 0.2 seconds to the first picture |
| Processor, nothing moving | 0.2 % of one core |
| Processor, live traffic graphs | Under 2 % of one core |
| Processor, no window | Under 0.1 % of one core |
| Memory of its own | 26 MB, or 6 MB when it starts without a window |

Motion runs at the full rate of your display, and nothing is drawn while nothing moves. Without a window it holds no graphics memory at all.

These are measurements of 0.3 on a desktop with a Ryzen processor and AMD graphics, with the 43 devices and 12 shares from the pictures above. Counting its part of the graphics libraries your desktop already uses, memory is 35 to 45 MB. NVIDIA's driver keeps more for every program that draws with it, which makes it 43 MB of its own and about 80 MB in all. The first start after an update takes about 130 MB there, because the driver then prepares what it draws with, and the next start is back to normal. A system monitor may show more, since many count shared libraries in full for every program. Measure it yourself with `mise run measure`.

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

You need [mise](https://mise.jdx.dev), the latest Blood release and the libraries listed in [development](docs/development.md). This also works on ARM, where nobody has tried it yet.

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

- Grayscale talks to the Tailscale service through its local socket, `/var/run/tailscale/tailscaled.sock`. When you open shared folders it also asks Tailscale's folder server, at `100.100.100.100`. It makes no other network requests of its own and collects nothing.
- While Overview, Devices or Network is open, it asks Tailscale to ping the devices that are online, to show how far away they are. Quiet phones and tablets are left to sleep.
- It reads `/proc` to list the ports and tunnels that are open on this computer, and which program and folder is behind each. The list never leaves the app.
- It reads the title of the pages you share from this computer, so a share can be called “Grafana” instead of a number. It only asks addresses on this computer that you already share, and never follows them elsewhere.
- It keeps your choices in `~/.config/grayscale`. “Start when I log in” adds one file to `~/.config/autostart`. While it runs, a small socket in `$XDG_RUNTIME_DIR` keeps a second copy from starting.
- It runs other programs when it needs them: `tailscale netcheck` for the network check, `systemctl` when you press Start Tailscale, `busctl` for notifications and to read your desktop's look, `gio` or `xdg-open` to open links and files, and your terminal with `ssh` when you ask for one.

## Good to know

- Removing or approving devices happens in Tailscale's admin console. Grayscale links to the right page.
- Screen readers can't read the app, because Blood's interface library doesn't support them on Linux yet.
- You can't drop files on the window yet. Use the file picker.
- Tab skips controls below the visible part of a long page until [anomalyco/blood#2242](https://github.com/anomalyco/blood/issues/2242) is solved. Scroll to them first.
- Tailscale doesn't tell whether other devices share something with the internet, so Services only speaks for this one.
- Blood is pre-alpha and Grayscale follows its latest release, so a new one can break the build until Grayscale has caught up. The finished downloads aren't affected.

## How it's made

The whole app is Blood, from the socket to the last pixel of each icon. It declares two C functions of its own, one that wakes the window when news arrives and one that gives freed memory back sooner. Each screen is a state, its messages, an update and a drawing. The tests run against the pretend Tailscale over a real socket, and never against yours.

[Development](docs/development.md) has the map, the commands and how to add a screen. Bug reports and pull requests are welcome.

## License

[MIT](LICENSE). The [licenses](licenses) folder covers what Grayscale ships with: Blood, wgpu-native and Notes Sans. Grayscale is an independent project. It isn't made or endorsed by Tailscale Inc.
