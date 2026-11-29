# Save Instants

A standalone [Morphe](https://github.com/MorpheApp) patch for Instagram. It keeps the Instants you
receive on your phone while you view them, and adds a **Save Instants** page to Instagram's own
Settings and activity screen where you can browse them, download them and choose whose Instants to
keep.

It started as a patch inside a personal fork of [HushGram](https://github.com/SysAdminDoc/HushGram)
and was split out so it can be installed on its own, next to upstream HushGram or without it, with no
fork to keep in sync.

## What it does

* Adds a **Save Instants** row at the top of *Settings and activity*. It opens a small menu:
  * **Save Instants** switch: capture on or off. **Off by default.**
  * **Saved Instants**: the browser for what was kept (grid and list, search, sender filter,
    download, delete).
  * **Capture Instants from**: usernames to capture from; empty means everyone.
  * **Licenses**: the open-source notices.
* A round **download button over Instagram's Instants viewer**, left of its grid icon, saves the Instant on
  screen in one tap. It is best effort: where an Instagram build changes the viewer, the patch still applies
  without it, warns in the patch log, and the menu row says it is unavailable. It can be switched off in the menu.
* While capture is on, an Instant you view is recorded. Nothing is captured from Instants you don't open.
* **Download** saves to `Pictures/Instants` or `Movies/Instants` in your gallery.

Captured Instants are recorded in a database inside Instagram's private app data. Clearing
Instagram's data or uninstalling it removes them, so download anything you want to keep.

## Using it

1. Build the bundle (below) or take `patches-<version>.mpp` from a release.
2. In **Morphe Manager**, add it as a local patch source.
3. Patch Instagram and install.

Supported Instagram version: see `INSTAGRAM_TARGET_VERSION` in
`patches/src/main/kotlin/app/morphe/patches/shared/compat/AppCompatibilities.kt`. Other versions
often still work; see [docs/UPDATING.md](docs/UPDATING.md) for how to check one and how to fix the
patch when Instagram changes.

## Building

Needs a JDK (21 or newer), the Android SDK (path in `local.properties`, `sdk.dir=...`) and Python 3.

```powershell
.\scripts\build.ps1            # wiring check, unit tests, then the bundle
.\scripts\build.ps1 -Offline   # same, from the local Gradle cache
```

The bundle is written to `patches\build\libs\patches-<version>.mpp`.

Morphe's Gradle plugin refuses to configure without GitHub credentials for its package registry.
`build.ps1` sets placeholder values, which is enough once the dependencies are cached. On a machine
with an empty cache, use a real token (`GITHUB_ACTOR` / `GITHUB_TOKEN`).

## Layout

```
patches/        the Kotlin patch (what is changed in Instagram)
  .../saveinstants/   the patch: media bridges, Instant hook, settings row, extension hookup
  .../misc/extension/ HushGram's bytecode-search helpers (kept identical to upstream)
  .../util/           HushGram's register-safety utilities (kept identical to upstream)
extensions/instagram/   the Java that runs inside Instagram (vault, pages, saving)
scripts/        build.ps1, patch-apk.ps1, check-wiring.py, dex.ps1 (search Instagram's code, no jadx needed)
docs/UPDATING.md        keeping it working on new Instagram versions
```

## Differences from the HushGram fork it came from

* One patch, one menu; no other HushGram setting is needed or present.
* English only (HushGram's translation table was not carried over).
* Downloads use a deliberately small saver: one file per Instant into the gallery, named
  `instant_<user>_<time>_<id>`. HushGram's quality choice, folder templates and DASH joining are not part of it.
* The capture database keeps its original name, `hushgram_instants.db`, so Instants captured by the
  old fork are still there after switching.

## License

GNU General Public License v3.0, with the additional Section 7 terms that apply to Morphe-derived
projects. See [LICENSE](LICENSE) and [NOTICE](NOTICE). This project is built on HushGram, Hushfacebook,
hushfeed and Piko, whose notices are reproduced in NOTICE and shown in the app under
*Save Instants > Licenses*.

Save Instants is an unofficial modification and is not affiliated with or endorsed by Instagram or Meta.