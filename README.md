# Local Combo

An unofficial personal fork of [Wrath Combo](https://github.com/PunishXIV/WrathCombo), a plugin for Final Fantasy XIV, based on version 1.0.4.29.

Not made, supported or endorsed by Team Wrath or Puni.sh. Please don't report problems with this fork to them.

## Install

1. In game, open `/xlsettings` and go to **Experimental**.
2. Add this under **Custom Plugin Repositories**, press **+**, then save:

   ```
   https://raw.githubusercontent.com/Offskee/LocalCombo/main/repo.json
   ```
3. Open `/xlplugins`, search for **Local Combo** and install it.

Disable Wrath Combo first, so the two don't run together.

## Releasing a build

Raise `<Version>` in `WrathCombo/WrathCombo.csproj`, add an entry to `Changelog` in `WrathCombo/LocalCombo.json`, and push to `main`. GitHub Actions builds it, publishes a release and updates `repo.json`. Without a new version, it only checks that the code compiles.

## Licenses

Wrath Combo and PunishLib are under the BSD 3-Clause License, and ECommons is under the MIT License. See `LICENSE`, `PunishLib/LICENCE.md` and `ECommons/LICENSE.md`.
