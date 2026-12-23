<img src="assets/icon.svg" width="64" height="64" alt="">

# Grayscale

A native Tailscale app for Linux, written in [Blood](https://github.com/anomalyco/blood).

![Overview, with live traffic, recent devices and the exit node in use](docs/pictures/overview.png)

## What you can do

- **Connect and disconnect** with one switch that is always in reach. If the Tailscale service is off, Grayscale offers to start it.
- **Find a device** by name, owner, tag or address. Copy its addresses, ping it, send it a file or open it in the admin console.
- **Choose an exit node** by country or device, see how far away each one is, and undo it if you change your mind.
- **Send and receive files** with Taildrop. Saving never overwrites a file you already have.
- **Share an app, a folder or a note** with your tailnet, or with the whole internet after you confirm it.
- **Check your network** in plain words, and see which devices connect directly.
- **Switch accounts** and change every Tailscale setting that belongs to this device.

Press <kbd>Ctrl</kbd> <kbd>K</kbd> to find any device, screen or action. <kbd>Ctrl</kbd> <kbd>/</kbd> lists the other shortcuts. The theme follows your desktop unless you pick one.

| | |
| --- | --- |
| ![Devices](docs/pictures/devices.png) | ![Exit nodes](docs/pictures/exit-nodes.png) |
| ![Files](docs/pictures/files.png) | ![Network](docs/pictures/network.png) |

The devices and people in these pictures are made up.

## Install

You need Tailscale, a Vulkan driver, [mise](https://mise.jdx.dev), Blood 0.0.19 and the build tools listed in [development](docs/development.md).

```sh
mise trust
mise run install
```

This puts Grayscale in `~/.local` and adds it to your app launcher. It doesn't need root.

Tailscale only takes orders from its operator. If Grayscale says it needs permission, run this once:

```sh
sudo tailscale set --operator=$USER
```

## Try it without touching your network

Grayscale comes with a pretend Tailscale. Every button works and nothing real changes.

```sh
mise run dev && mise run faked
dist/faked --socket /tmp/pretend.sock &
dist/grayscale-dev --socket /tmp/pretend.sock --netcheck dist/faked
```

## Good to know

- Removing or approving devices happens in Tailscale's admin console. Grayscale links to the right page.
- Screen readers can't read the app yet, because Blood's interface library doesn't support them on Linux.
- Blood is pre-alpha. Grayscale pins the exact version of everything it builds with.

[Development](docs/development.md) explains how the app is put together. Notes Sans is under the [SIL Open Font License](assets/fonts/OFL.txt). Grayscale is not made by Tailscale.
