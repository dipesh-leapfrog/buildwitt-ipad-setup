# FieldTime on a physical iPad

Run the FieldTime iOS app on your own iPad or iPhone over a USB cable, with live reload and your local backend, using one command:

```bash
ipad
```

## Set it up with your AI assistant

Give your AI coding assistant (Claude Code, Cursor, etc.) this repo's link and say:

> Set up FieldTime on my iPad using this repo.

It follows [AGENTS.md](AGENTS.md): checks your Mac, installs what's missing, sets up signing with your Apple ID, and builds the app. It tells you when it needs you to do something only you can do, such as signing in to your Apple ID or tapping **Trust** on the iPad.

## Set it up yourself

```bash
git clone git@github.com:dipesh-leapfrog/buildwitt-ipad-setup.git ~/projects/buildwitt-ipad-setup
cd ~/projects/buildwitt-ipad-setup
./install.sh
ipad doctor
```

Fix what `ipad doctor` reports (each problem comes with a fix), then:

```bash
ipad signing
ipad build
```

## Commands

| Command | What it does |
|---|---|
| `ipad` | Starts Metro if needed and opens the app on the iPad |
| `ipad build` | Rebuilds and installs the app (after native changes, or every 7 days on a free Apple account) |
| `ipad logs` | Restarts the app with native iOS logs in the terminal |
| `ipad status` | Shows the device, USB link, Metro, backend and build settings |
| `ipad doctor` | Checks every prerequisite and says how to fix what's missing |
| `ipad signing` | Sets up signing with your own Apple account |

## Why USB?

The office Wi-Fi blocks devices from talking to each other, so the iPad reaches your Mac's dev server and backend over the USB cable instead. Details and fixes for known problems are in [docs/troubleshooting.md](docs/troubleshooting.md).
