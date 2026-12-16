# AGENTS.md — Low-Token Developer Guide (`Smart Building Conversion`)

> **Target**: CK3 `1.21.* (Florin)` | **Current Version**: `v0.1.0-beta`
> **CRITICAL TOKEN WARNING**: `common/scripted_effects/sbc_building_effects.txt` is **~9,000+ lines** (auto-generated for 609 building series, Tiers 1–10). **NEVER call `read_file` on the full file!** Read only lines `1–55` to inspect the pattern, use `Select-String` for targeted lookups, and edit it programmatically via PowerShell/Python.

---

## 1. Exact Local Paths

| Purpose | Path |
| --- | --- |
| **Live Mod (edit here)** | `C:\Users\user\Documents\Paradox Interactive\Crusader Kings III\mod\smart_building_conversion` |
| **Launcher Descriptor** | `C:\Users\user\Documents\Paradox Interactive\Crusader Kings III\mod\smart_building_conversion.mod` |
| **Git Mirror (`mod/` subdir!)** | `C:\Users\user\.gemini\antigravity\scratch\ck3-smart-building-conversion\mod\` |
| **Vanilla CK3 `1.21.1.1`** | `D:\SteamLibrary\steamapps\common\Crusader Kings III\game\common\buildings\` |
| **Game Error Log (check FIRST)** | `C:\Users\user\Documents\Paradox Interactive\Crusader Kings III\logs\error.log` |

---

## 2. File Responsibility Map

| File (under `common/` or `localization/`) | Responsibility |
| --- | --- |
| `on_action/sbc_building_on_actions.txt` | Hooks `on_game_start_after_lobby`, `yearly_playable_pulse`, `on_title_gain`, `on_building_started`, `on_building_completed`, `on_building_cancelled` (player domain only). Tracks `sbc_has_snapshot` and runs completion-time replacement detection before applying conversion. |
| `scripted_effects/sbc_building_effects.txt` | `sbc_upgrade_building_in_district` helper + auto-generated `sbc_snapshot_province_buildings`, `sbc_detect_replaced_building`, `sbc_apply_converted_level` (~9k lines — NEVER read whole file!) |
| `game_rules/sbc_game_rules.txt` | `sbc_conversion_mode_rule` (`sbc_mode_minus_one`, `sbc_mode_full`, `sbc_mode_off`) in `sbc` tab |
| `localization/english/sbc_l_english.yml` | English loc (**UTF-8 with BOM** required) |
| `localization/simp_chinese/sbc_l_simp_chinese.yml` | **Traditional Chinese** loc (matches `[1.21.1]繁體中文` mod; **UTF-8 with BOM** required) |

---

## 3. CK3 `1.21 (Florin)` Hard Rules (Do Not Violate)

1. **`add_building` MUST run in `district` scope (NEVER `province` scope!)**:
   - In CK3 `1.21`, `has_building` works on `province`, but `add_building` on `province` throws `Wrong scope for effect: province, expected district` and silently fails!
   - Always upgrade via `sbc_upgrade_building_in_district = { TIER1 = <tier1_id> TARGET = <target_id> }`, which locates the matching `random_built_regular_district`, `holding_district`, `resource_district`, `trade_post_district`, `great_district`, or `special_district` and calls `add_building` inside it.
2. **Isolate Primary vs. Sub-Building State**:
   - Use `sbc_pending_primary` for primary district buildings and `sbc_pending_sub` for sub-buildings (never reintroduce legacy `sbc_pending_level`).
   - Clear both variables on `on_building_cancelled` to prevent cancel exploits.
3. **Never Exceed Vanilla Caps**:
   - Sub-buildings must obey host `district_level_requirement`; primary/resource buildings must obey `holding_district_level_2/3/4_trigger` and era/innovation `building_*_trigger`.
4. **Zero `.gui` and Zero Vanilla Building File Overwrites.**
5. **Docs Split**: Keep `WORKSHOP_DESCRIPTION.md` **short & evergreen** (linking to GitHub for full details so the user doesn't have to constantly update Steam Workshop); put all full specs, numbers & changelogs in `README.md` on GitHub.

---

## 4. Low-Token Validation & Sync Command

Run after any edit before committing (bumps both `descriptor.mod` and `../smart_building_conversion.mod`):
```powershell
$m='C:\Users\user\Documents\Paradox Interactive\Crusader Kings III\mod\smart_building_conversion'
$r='C:\Users\user\.gemini\antigravity\scratch\ck3-smart-building-conversion'
Get-ChildItem "$m\common" -Filter *.txt -Recurse | ForEach-Object { $o=0;$c=0; Get-Content $_ | ForEach-Object { $s=($_ -split '#',2)[0]; $o+=([regex]::Matches($s,'\{')).Count; $c+=([regex]::Matches($s,'\}')).Count }; if($o -ne $c){ throw "Brace mismatch: $_ ($o/$c)" } }
$rawAdd = (Select-String "$m\common\scripted_effects\sbc_building_effects.txt" -Pattern "add_building\s*=").Count
if ($rawAdd -ne 6) { throw "Expected exactly 6 add_building calls inside sbc_upgrade_building_in_district, found $rawAdd" }
Get-ChildItem "$m\localization" -Filter *.yml -Recurse | ForEach-Object { $b=[IO.File]::ReadAllBytes($_); if($b[0]-ne 0xEF -or $b[1]-ne 0xBB -or $b[2]-ne 0xBF){ throw "Missing UTF-8 BOM: $_" } }
robocopy "$m\common" "$r\mod\common" /MIR /NFL /NDL /NJH /NJS | Out-Null
robocopy "$m\localization" "$r\mod\localization" /MIR /NFL /NDL /NJH /NJS | Out-Null
Copy-Item "$m\descriptor.mod" "$r\mod\descriptor.mod" -Force
```
