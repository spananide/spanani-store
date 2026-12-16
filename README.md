<p align="center">
  <img src="docs/banner.png" alt="spanani Store banner" width="100%">
  <br><br>
  <b>Your own app store for iPhone.</b><br>
  A personal iPhone app store built on SideStore that installs and refreshes apps on-device with your free Apple ID.
  <br><br>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-AGPL--3.0-9955E7?style=flat-square" alt="License: AGPL-3.0"></a>
  <a href="https://github.com/spananide/spanani-store/releases"><img src="https://img.shields.io/github/v/release/spananide/spanani-store?style=flat-square&color=9955E7" alt="Latest Release"></a>
  <a href="https://github.com/spananide/spanani-store/releases"><img src="https://img.shields.io/github/downloads/spananide/spanani-store/total?style=flat-square&color=9955E7&label=Downloads" alt="Total downloads"></a>
  <img src="https://img.shields.io/badge/Platform-iOS%2017%2B-9955E7?style=flat-square" alt="Platform: iOS 17+">
</p>

<p align="center">
  <img src="docs/showcase.png" width="100%" alt="spanani Store on iPhone: Discover, My Apps, app detail and Settings">
</p>

## Highlights

**Keep apps alive**
- **No VPN needed**: Runs without a local VPN app.
- **Slot management**: Expiry countdown, slot usage bar for up to 3 active apps, and a Refresh All button.
- **Renewal reminders**: Countdown in the app with reminders 24 hours before expiry.
- **Home screen widget**: Shows remaining days before certificate expiry.

**Find apps**
- **Custom sources**: Add AltStore source JSON URLs to browse community repositories.
- **IPA sideloading**: Install any `.ipa` directly from the Files app using the + button on Discover.
- **Changes feed**: View latest versions and release notes across all configured sources.
- **Included app**: FMHY reader included in default source (`spananide/fmhy-ios`).

**Make it yours**
- **Favourites**: Save favourite apps for quick access.
- **spanani interface**: Dark purple aesthetic with Bricolage Grotesque typography and 3D mark.
- **Windows installer**: One-click setup tool for Windows 10 and 11.

## Install

### Requirements
- iPhone with iOS 17+
- Windows 10/11 PC (Linux AppImage and `.deb` are also in Releases, less tested)
- iTunes from apple.com (not the Microsoft Store) for the Apple device driver
- Free Apple ID

1. **Download the installer**  
   Download `spanani-Installer-setup.exe` from [Releases](https://github.com/spananide/spanani-store/releases/latest) and run it.

2. **Connect and install**  
   Connect your iPhone, unlock it, and tap Trust. Sign in with your free Apple ID in the installer and click Install.

3. **Trust the certificate**  
   On your iPhone, open Settings > General > VPN & Device Management and trust your Apple ID certificate. No VPN app is needed.

4. **Weekly renewal**  
   Free Apple ID certificates expire after 7 days. Run the installer again once a week to renew. The app shows a countdown and sends a reminder.

<p align="center">
  <img src="docs/screenshots/installer.png" width="640" alt="spanani Installer">
</p>

## Community apps

Missing an app? Open **Discover**, scroll to the bottom and tap **Suggest an app**, then pick an `.ipa` from Files. Every file is checked by hand before it goes live. Accepted apps show up in Discover as Community apps. They are not made by spanani.de. Only send apps you are allowed to share; cracked or paid apps are declined.

## FAQ

<details>
<summary>Is my Apple ID safe?</summary>
It is only sent to Apple; stored in the iOS Keychain.
</details>

<details>
<summary>Why 7 days?</summary>
Limit of free Apple IDs. Run the installer again once a week to renew.
</details>

<details>
<summary>Can I add other sources?</summary>
Yes. In the Sources tab, tap +.
</details>

<details>
<summary>Is this affiliated with Apple, SideStore or FMHY?</summary>
Not affiliated with, endorsed by or sponsored by Apple, SideStore, AltStore or FMHY.
</details>

## Repository layout

- Repo root: the store (SideStore-based, AGPL-3.0)
- `lc/`: the iPhone app (LiveContainer-based, AGPL-3.0, see [lc/LICENSE](lc/LICENSE))
- `installer/`: the Windows/Linux installer (iloader-based, MIT, see [installer/LICENSE](installer/LICENSE))
- `source/source.json`: the app catalogue

## Build from source

Requires macOS with Xcode 15+ and Rustup.

- Run `make build fakesign ipa` to build `SideStore.ipa`.
- The GitHub Actions workflow `Release` builds the store, `lc/`, and `installer/`, and publishes a release on tags `v*`.
- UI lives in the Swift package `SpananiUI/`.
- Engine bridge is in `AltStore/SpananiBridge.swift`.
- `SpananiPreview/` renders screenshots in CI.

## Credits and licence

- Built on [SideStore](https://github.com/SideStore/SideStore) (AGPL-3.0), which is a fork of AltStore by Riley Testut.
- Uses `em_proxy` and `minimuxer`.
- Typography: Bricolage Grotesque (SIL OFL).
- Licence: AGPL-3.0, see [LICENSE](LICENSE). Source of the store UI is in this repo.

## Disclaimer

Not affiliated with, endorsed by or sponsored by Apple, SideStore, AltStore or FMHY. Sideloading is done with your own Apple ID at your own risk.
