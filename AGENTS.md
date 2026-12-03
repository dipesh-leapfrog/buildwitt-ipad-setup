# Instructions for AI assistants

You are helping a FieldTime developer run the FieldTime iOS app on a **physical iPad or iPhone connected to their Mac by USB cable**, in development mode (live reload from Metro, API from their local backend).

This repo gives them one command, `ipad`, and this file tells you how to get them from nothing to a running app. Work through the phases in order. Skip what `ipad doctor` already reports as done.

## Rules

1. **Check before you change.** Start with `ipad doctor` (after Phase 1) and fix only what it reports. Rerun it after each fix.
2. **Some steps are the human's.** You cannot do these; tell the person exactly what to tap or type, then wait for them to say it's done:
   - signing in to an Apple ID (Xcode > Settings > Accounts) and anything asking for an Apple ID password or 2FA code;
   - any `sudo` command (it needs their Mac password);
   - on the device: tapping **Trust**, entering the passcode, turning on **Developer Mode**, trusting the developer app certificate;
   - installing Xcode from the App Store;
   - asking IT for network changes.
3. **Never turn off or reconfigure security tools** (Cloudflare WARP, Bitdefender, firewall) to make things work. If WARP is the problem, the fix is an IT exclusion (Phase 6). Ask before even disconnecting WARP for a test.
4. **Don't commit anything to the FieldTime repo.** Everything this setup changes there is gitignored (`frontend/ios/`, `.env`). Signing settings are saved in `~/.config/fieldtime-ipad/config`, outside the repo.
5. **Don't put secrets in chat or files you create.** `.env` values come from a teammate or the team's secret store; ask the person to paste them into the file themselves.
6. When something fails, read [docs/troubleshooting.md](docs/troubleshooting.md) before guessing. It records problems already solved, with evidence.

## Phase 1: Install the `ipad` command

```bash
./install.sh
```

Run it from this repo's folder. It links `~/.local/bin/ipad` to `bin/ipad` and adds `~/.local/bin` to `PATH` if needed (the person may need a new terminal). Then:

```bash
ipad doctor
```

## Phase 2: Mac tools

What `ipad doctor` checks, and how to fix each:

| Need | Check | Fix |
|---|---|---|
| Xcode (current version) | `xcodebuild -version` | **Human:** install from the App Store and open it once. |
| Xcode selected | `xcode-select -p` shows `/Applications/Xcode.app/...` | **Human:** `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` |
| Xcode first launch and licence | `xcodebuild -checkFirstLaunchStatus` | **Human:** `sudo xcodebuild -runFirstLaunch` |
| iOS platform | `xcodebuild -showsdks` lists `iphoneos` | `xcodebuild -downloadPlatform iOS` (large download) |
| Homebrew | `brew --version` | Follow https://brew.sh (**human**: the installer asks for their password) |
| CocoaPods | `pod --version` | `brew install cocoapods` |
| Node 24+ | `node -v` | Install nvm (https://github.com/nvm-sh/nvm), then `nvm install 24 && nvm alias default 24` |
| Docker Desktop | `docker info` | Needed for the backend's Postgres. **Human:** install from docker.com. |

## Phase 3: FieldTime project

The script looks for FieldTime at `~/projects/field-time`, or in whichever FieldTime checkout the terminal is in. If it is elsewhere, use that checkout's folder or set `FIELDTIME_DIR`.

1. Clone if missing: `git clone git@github.com:buildwitt-dev/field-time.git ~/projects/field-time`
2. **Read FieldTime's own `AGENTS.md`** and follow it to get the **backend** running (Postgres in Docker, migrations, `backend/.env` with PropelAuth keys, `npm run start:dev`). Check: `curl http://localhost:3000/api/v1/health` returns 200.
3. Frontend:
   ```bash
   cd ~/projects/field-time
   npm run build:validation
   cd frontend
   cp -n .env.example .env   # then the person fills in values from a teammate
   npm ci
   ```
   The `npm start` and `npm run ios` scripts also load missing `EXPO_PUBLIC_*` values from AWS Secrets Manager. If that prints `could not read …`, the person may need `aws sso login` (ask a teammate for the AWS profile) or must fill `.env` by hand.
4. `frontend/GoogleService-Info.plist` (Firebase) comes from a teammate. Without it the app still runs, without push notifications.
5. Generate the native iOS project if `frontend/ios/` is missing:
   ```bash
   cd ~/projects/field-time/frontend
   npx expo prebuild -p ios
   ```

## Phase 4: Apple account and signing

A **free Apple ID** works. A paid team membership is not needed.

1. **Human:** Xcode > Settings > Accounts > **+** > Apple ID, sign in. Select the account, click **Manage Certificates…**, then **+** > **Apple Development** if none is listed.
2. Then:
   ```bash
   ipad signing
   ```
   It reads the team ID from the Apple Development certificate and picks the bundle ID `com.<mac-username>.fieldtime`. If several teams are found, it lists them: ask the person which to use and pass `--team <ID>`. If Xcode later says the bundle ID is taken, use `--bundle-id com.<something-unique>.fieldtime`.

Why: the app's real bundle ID (`com.buildwitt.fieldtime`) belongs to the company's Apple team, so a personal team must sign a different one. The settings are saved outside the repo and re-applied by `ipad build` whenever `ios/` is regenerated.

Limits of a free account: the signing profile **expires after 7 days** (then run `ipad build` again), and Apple limits how many apps a free team can install per device.

## Phase 5: Connect the iPad

1. **Human:** connect with a **data** USB-C cable (some charging cables carry no data), unlock the device, tap **Trust**, enter the passcode.
2. **Human:** turn on **Developer Mode**: Settings > Privacy & Security > Developer Mode > On, restart, then confirm after the restart. If the switch is missing, open Xcode > Window > Devices and Simulators with the device connected, wait for it to appear, and look again.
3. Check: `xcrun devicectl list devices` shows the device as **connected**, and `ipad doctor` shows "paired", "Developer Mode on" and "Xcode tunnel connected".

If the device stays **connecting** or **unavailable**, see "Device stuck on connecting" in the troubleshooting doc.

## Phase 6: Network (office)

- The office Wi-Fi has **client isolation**: devices cannot reach each other over Wi-Fi. That is why everything goes over the USB cable. Don't try to make Wi-Fi work.
- **Cloudflare WARP** must exclude `169.254.0.0/16` and `fd00::/8` from its tunnel; `ipad doctor` checks both. These are organization-wide policy, so they should already be there. If not, the person asks IT, using the message in the troubleshooting doc.

## Phase 7: Build and run

With the backend running:

```bash
ipad build
```

The first build takes several minutes. It installs and opens the app.

- **First install on a free account:** iOS blocks the app as an "Untrusted Developer". **Human:** Settings > General > VPN & Device Management > (their Apple ID) > Trust. Then run `ipad`.
- If the build fails on signing, rerun `ipad signing` and check the troubleshooting doc.

Then confirm with `ipad status`: device connections to Metro and to the backend should be above 0.

## Daily use (tell the person)

| Command | When |
|---|---|
| `ipad` | Every day: starts Metro if needed and opens the app. With Metro running, tapping the app icon also works. |
| `ipad build` | After native changes (new native packages, `app.config.ts`), after `ios/` is regenerated, or when signing expires (7 days on a free account). |
| `ipad logs` | Native iOS logs (crashes, native modules). JS `console.log` appears in the Metro terminal; press `j` there for React Native DevTools. |
| `ipad status` | What's connected: device, USB link, Metro, backend, build settings. |
| `ipad doctor` | Something is wrong: checks every prerequisite. |

Overrides: `IOS_DEVICE=<udid>` picks a device when several are connected; `FIELDTIME_DIR=<path>` picks a FieldTime checkout.

Don't use plain `npm run ios` for the device: it builds with `API_URL=localhost` from `.env`, which on the iPad means the iPad itself.
