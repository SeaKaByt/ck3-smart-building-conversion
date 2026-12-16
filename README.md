# Smart Building Conversion (Crusader Kings III)

> **Stop losing years of construction and thousands of gold when replacing high-level buildings — preserve your building level automatically using CK3's native Replace button!**

[![CK3 Version](https://img.shields.io/badge/CK3-1.21.*%20(Florin)-gold)](https://www.paradoxinteractive.com/games/crusader-kings-iii)
[![Version](https://img.shields.io/badge/Release-v1.0.0-brightgreen)](https://github.com/SeaKaByt/ck3-smart-building-conversion)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

> **For Contributors & AI Agents**: Read [AGENTS.md](AGENTS.md) before modifying `sbc_building_effects.txt` (critical token-saving & CK3 `1.21` district-scope rules).

---

## Why This Mod Exists

In vanilla Crusader Kings III, clicking **Replace Building** on a Level 5 building wipes out everything and forces you to rebuild the new building from **Level 1**, wasting thousands of gold and decades of build time.

**Smart Building Conversion (SBC)** fixes this seamlessly — with **ZERO `.gui` overwrites** and **ZERO clunky custom menus**:
1. Simply use CK3's **native Replace Building button** on any high-level building in your domain.
2. Pay the normal Level 1 renovation cost and wait for the short Level 1 build to finish.
3. The moment it finishes, your new building **automatically inherits the previous building's foundations** and upgrades to **Level `Old - 1`** (recommended default, e.g. Lv 5 → Lv 4) or **100% Full Level** (selectable via Game Rule)!

---

## Features

- **CK3 `1.21 (Florin)` Native District-Scoped Upgrades**: Automatically locates the matching district (`regular_district`, `holding_district`, `resource_district`, `trade_post_district`, `great_district`, and `special_district`) and runs `add_building` inside the proper `district` scope (`sbc_upgrade_building_in_district`), ensuring reliable upgrades across all 609 building series with zero `error.log` errors.
- **Works Natively with CK3's Replace Button**: No extra UI buttons or decisions required.
- **Mid-Save & Conquest Compatible**: Safe to add mid-save. Snapshots player holdings on game start, yearly pulse, title gain (`on_title_gain`), and construction start (`sbc_has_snapshot`), and detects the replaced building at completion time when CK3 removes the old structure.
- **Complete CK3 `1.21.* (Florin)` Coverage (609 Building Series, Tiers 1–10)**: Covers **58 primary district series** (including 10-tier resource lines) and **551 sub-building series** across Regular, Duchy Capital/Office, Resource District, Holding District, Great District, Trade Post, and Entrepot buildings.
- **Strict Vanilla Rule Enforcement (Cap, Holding Tier & Era Safety)**:
  - **Sub-building level NEVER exceeds its host primary building's `district_level_requirement`**: Even in *100% Full Level* mode, a sub-building is safely clamped to what its current host primary building allows.
  - **Holding-tier & innovation gates**: Primary and resource buildings also respect `holding_district_level_2/3/4_trigger` and era/innovation unlocks so nothing ever upgrades past what your castle/city/era permits.
  - **Clean Primary vs. Sub-building Isolation**: Replacing a high-level primary district (which shrinks sub-building slots under *Keep Level - 1*, e.g. Lv 4 → Lv 3) isolates `sbc_pending_primary` from wiped sub-buildings so destroyed sub-buildings never corrupt the new primary building's level.
- **Cancel-Safe**: Cancelling a replacement construction cleanly clears pending conversion state (`on_building_cancelled`) so empty-slot exploits cannot happen.
- **Dedicated Game Rules Tab (`Smart Building Conversion`)**:
  - **Keep Level - 1 (Recommended, Default)**: Balanced renovation trade-off — saves decades of rebuilding while preventing free mid-war building swaps.
  - **Keep 100% Full Level**: Preserves the exact previous level (clamped safely to the new building's max level).
  - **Disabled**: Vanilla behavior.
- **Zero Performance Impact**: Tracks only player domain holdings on construction start/completion and yearly pulse.
- **100% UI & Modlist Compatible**: Zero `.gui` overwrites and zero vanilla building-file overwrites. Works cleanly alongside **Realpolitik AI**, **Court Education Manager**, **More Interactive Vassals**, and UI mods.
- **Languages**: English & Traditional Chinese (`繁體中文`).

---

## Recommended Collection & Companion Mods

- **Steam Workshop Collection**: **[Strategic & Immersive CK3 (1.21 Florin)](https://steamcommunity.com/sharedfiles/filedetails/?id=3855621142)**
- **Companion Mods**: **Realpolitik AI** & **Court Education Manager**

## Feedback & Contributing

Open an **Issue** on GitHub or comment on Steam Workshop with any bug reports or compatibility notes!
