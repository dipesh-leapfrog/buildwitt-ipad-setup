# Troubleshooting

Problems already investigated on an office Mac, with what proved each cause. Start with `ipad doctor` and `ipad status`.

## How the connection works

```text
iPad ── USB cable ──> Mac
        │
        ├─ Xcode tunnel (IPv6 fd00::/8)        install, launch, debug
        └─ USB network link (169.254.x.x)      the app reaches <mac>.local:8081 (Metro)
                                               and <mac>.local:3000 (backend API)
```

- Nothing is port-forwarded. The iPad connects straight to the Mac's ports over the USB network link.
- `<mac>.local` is the Mac's Bonjour name (`scutil --get LocalHostName`). The iPad resolves it over USB, so it keeps working when the 169.254 address changes after a replug.
- `ipad build` bakes `<mac>.local` into the build (`ip.txt` for Metro, `API_URL` for the backend). `ipad` also passes `-RCT_jsLocation <mac>.local:8081` at launch.

## Device stuck on "connecting" / "unavailable"

**Cause found:** Cloudflare WARP blocked TCP over Xcode's USB tunnel (`fd00::/8` addresses). Ping worked but every TCP connection failed. Disconnecting WARP fixed it immediately, and it kept working with WARP on once IT excluded `fd00::/8`.

Fix: WARP must exclude `fd00::/8` and `169.254.0.0/16` (`ipad doctor` checks). After IT changes the policy, reconnect so the Mac picks it up:

```bash
warp-cli disconnect && warp-cli connect
```

Other causes: a charge-only cable, the device locked, or Trust not tapped. Replug, unlock, and check Xcode > Window > Devices and Simulators.

Message for IT, if the exclusions are missing:

```text
Hi team, please exclude 169.254.0.0/16 (IPv4 link-local, USB device links) and fd00::/8 (IPv6 ULA, Xcode USB device tunnels) from the WARP split tunnel for iOS developers. Without them, Xcode can't connect to a USB-connected iPad and the app can't reach the dev server on the Mac. Both ranges are local to the cable between the Mac and the device. Thanks!
```

## App opens to a blank or splash screen, then "TurboModuleManager: Timed out waiting for modules to be invalidated"

**Cause found:** the app couldn't reach Metro, so it never got its JavaScript. React Native gave up after about 30 seconds and its cleanup then hit a 10-second limit; that cleanup message is what you see. It is a side effect, not the real problem.

Why Metro was unreachable: a plain `npm run ios` writes the Mac's **Wi-Fi** address into the build, and the office Wi-Fi has **client isolation** (confirmed by IT), so the iPad can't reach the Mac over Wi-Fi.

Fix: use `ipad build` and `ipad`, which use the USB link. Check `ipad status`: "Metro host" must be the Mac's `.local` name and "device connections now" above 0.

## App loads but API calls fail

Check `ipad status`:
- **API_URL is `http://localhost:3000/...`**: the build came from plain `npm run ios`. On the iPad, localhost is the iPad itself. Run `ipad build`.
- **Backend health FAILED**: the backend isn't running, or isn't on port 3000. Start it (FieldTime `AGENTS.md`).
- **Backend device connections stay 0**, with health OK: confirm the iPad is on the USB link (`ipad doctor` → "USB network link").

## Signing errors in `ipad build`

- *"No Account for Team"* or *"No signing certificate"*: sign in to Xcode > Settings > Accounts and create an Apple Development certificate (Manage Certificates), then `ipad signing`.
- *"Failed to register bundle identifier"* or *"not available"*: someone else has that ID. Run `ipad signing --bundle-id com.<unique>.fieldtime`, then `ipad build`.
- *"Personal development teams do not support the Push Notifications capability"*: an entitlement was added to `ios/BuildWitt/BuildWitt.entitlements`. A free team can't sign it. Remove that key locally (`ios/` is gitignored), or sign with the company team.
- App installed but iOS says **Untrusted Developer**: Settings > General > VPN & Device Management > your Apple ID > Trust.
- Worked last week, now won't open: free signing expires after 7 days. Run `ipad build`.

## `ios/` was regenerated (`expo prebuild`)

It resets the bundle ID, team, and the Metro-host setting in `ios/.xcode.env.local`. `ipad build` re-applies all of them, so just run it.

## Several devices connected

`ipad` picks the first iPhone/iPad connected by USB. Choose one explicitly:

```bash
xcrun devicectl list devices
IOS_DEVICE=<udid> ipad
```

## Logs

- JavaScript (`console.log`, errors): the Metro terminal. Press `j` there for React Native DevTools.
- Native (crashes, native modules): `ipad logs`.
- Everything from the device: Console app on the Mac, select the device, Start, search for the app name.
- Backend: the terminal running `npm run start:dev`.
