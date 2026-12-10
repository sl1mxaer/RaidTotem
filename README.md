# FantaRaidTotems

Independent World of Warcraft: Forever raid/party assignment addon, inspired by the functional workflow of RaidTotems by Xianghar. No original source, XML, artwork or bundled libraries are included. The uploaded reference was RaidTotems 1.4 for client 4.3 (Interface 40300).

**Status: 0.1.0-alpha.5 — FantaTradeOrders visual style (development), not a stable release.**

- /rtt, /raidtotems, /fantaraidtotems
- Minimap launcher: left click toggles the window, right click sends assignments; drag to move. Uses the shared LibDataBroker/LibDBIcon libraries when loaded at initialization, otherwise a named native minimap button for collector discovery. Position is saved. No required libraries.
- One row per shaman, subgroup, four element assignments; 21 catalogue entries, from Forever spellbook data. No talent inspection or Earth Shield.
- Party/raid and whisper distribution, custom channels, version handshake, best-effort historical RAIDTOTEMS protocol 103 for unambiguous single-token names.
- Named presets, saved settings, optional FantaRTT castsequence macro and native three-page multicast bar setup via explicit Apply to self.
- English, Russian, German and French UI; spell names use the game locale.
- No required external libraries or combat log. Protected mutations and messaging are disabled in combat; inaccessible data is not used.

## Installation

Clone the dev branch into an AddOns folder named exactly FantaRaidTotems (the repository itself is named RaidTotem).

`git clone --branch dev https://github.com/sl1mxaer/RaidTotem.git FantaRaidTotems`

## Current limitations

Client source reviewed: Gethe/wow-ui-source, forever, 1.60.1.71346. Interface 16001 is the previously runtime-confirmed project baseline and is still used by the current ForeverTotems reference addon; verify /dump select(4,GetBuildInfo()).
Actual game testing is required. Native multicast setters, macro APIs and chat restrictions are not assumed working solely from source. Empty multicast slots are not cleared automatically. No spell is cast by the addon. The legacy protocol does not support names containing whitespace. TotemTimers detection skips native multicast writes when loaded; oRA-specific integration is not implemented. Minimap integration uses the standard LibDBIcon registration when both shared libraries are present, otherwise a native button named FantaRaidTotemsMinimapButton. It never forces a reparent or reanchor after initialization; collectors manage the layout. Collector-specific compatibility is not yet verified in the game. Received assignments do not automatically modify a player's macro or bar; the player explicitly applies them. Incoming group messages are ignored while restricted/in combat. Third-party legacy protocol acceptance requires runtime validation.

## Sources

- https://github.com/Gethe/wow-ui-source/tree/forever
- https://github.com/bverger/ForeverTotems (API reference only)
- https://www.wowhead.com/forever/spells/abilities/shaman/name%3Atotem
- https://warcraft.wiki.gg/wiki/API_SetMultiCastSpell

See TESTING.md for the initial verification procedure.

## Test release

Download the installable FantaRaidTotems ZIP from https://github.com/sl1mxaer/RaidTotem/releases (not Source code). The alpha.3 migration preserves valid assignments and presets, removes retired Earth Shield data and invalid totems. The 21-spell catalogue excludes unconfirmed Decoy Totem; confirm actual learned spell IDs and element slots with `/rtt totems` on a shaman. The legacy wire target field remains an ignored placeholder for alpha.2 compatibility. Settings use checkboxes and localized tooltips.

## Alpha.4: assignment warnings

Classifies all 21 catalogue entries by raid, party or utility. Checks duplicates within the same subgroup, raid-wide duplicates, and Windfury/Flametongue exclusive buffs (including on the same shaman). Each rule can be disabled. Advisory only: actual range, aura uptime and stacking are not evaluated. Sources: https://wowforevercodex.com/blog/2026-10-16-wow-forever-raid-wide-buffs and https://www.wowhead.com/forever/changes/spellbook/shaman/stoneskin-totem. Group scope and stacking should be verified in the client. A release-request file triggers only the explicitly requested alpha.4 build; ordinary changes to code or TOC do not publish.

## Alpha.5 (dev)

UI theme follows the actual FantaTradeOrders UI.lua at sl1mxaer/FantaTradeOrders commit 6793e792fe417e4e97b7c9dfc44ec85289b605a4: gold text, warm dark backdrops, flat buttons, striped rows and matching native checkboxes. All totem choices fit without pagination or counters. Long generic menus retain wheel scrolling with a slim indicator. The element header icons match the 36px assignment icons. No gameplay or protocol changes. Alpha.4 remains the published test build until explicitly releasing a new version.
