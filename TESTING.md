# Alpha 1 runtime checklist

1. Close the game. Clone dev into Interface/AddOns/FantaRaidTotems. Restart client and enable addon.
2. Run /console scriptErrors 1, /rtt debug and /rtt. Record client build/TOC and errors.
3. On a shaman, verify the self row, localized names/icons, click each element and choose a totem or None. On a non-shaman solo, verify empty state.
4. Save, rename, load, update and delete a preset. Verify /reload and persistence.
6. Have a second player install the same build. Verify both see compatibility dots and that a Send click transmits all four assignments and target to the other client. Test clear assignment and names with realm suffixes. Test public group chat and whisper fallback with a player without addon. Capture blocked messages or error texts.
9. Verify /reload and cold restart with settings. Test /rtt debug. Legacy TotemTimers and interoperability require separate two-client tests.

## Alpha 2 minimap checklist

- Fully restart WoW after updating the TOC. With no icon collector, confirm the icon appears, left click toggles the window, hover shows a tooltip, and dragging saves position through /reload.
- Enable your minimap button collector, reload, confirm exactly one icon in the drawer and no extra icon left on the minimap. Test clicks and tooltip inside the drawer, then disable the collector and restart to check the standalone icon returns.
- /rtt debug reports `minimap LibDBIcon-1.0` or `minimap native: FantaRaidTotemsMinimapButton`. Test with and without shared libraries; no library installation is mandatory.

## Alpha 3

- On a level 60 shaman, run `/rtt totems` out of combat and capture all four element lists. Include screenshots of the native totem bar menus if any totem is missing or misclassified.
- Confirm the 4 element menus contain 4 Fire, 5 Earth, 6 Water and 6 Air totems (spell names resolved from client; unavailable IDs may be hidden). Mana Tide requires learning it; Decoy is excluded pending runtime confirmation.
- Verify no Earth Shield or talent columns/options remain. Hover every setting; toggle both checkboxes and reload. Test settings at different UI scales and in ruRU/enUS.
- Verify upgrading alpha.2 preserves valid assignments, presets and minimap settings, but discards the obsolete target and invalid Decoy assignment. Exchange assignments with alpha.2 where the selected totems exist in both catalogues.

## Alpha.4

- Assign Mana Spring to two shamans in different subgroups (no warning); move one into the other's subgroup (both icons marked). Move back and verify the marks disappear.
- Assign Strength of Earth to two shamans across subgroups (both marked); assign Searing to both (no warning). Test Windfury plus Flametongue, including on one shaman; Grace of Air must not conflict with either.
- Toggle each warning separately; load a preset and receive assignments; check that conflicts involving a shaman beyond the visible page are included. Send remains enabled. Verify header rows are non-clickable and scope tooltips appear.
- Verify spell scope and stacking in game; check UI at various scales. In combat or with unreadable roster, warnings are unavailable until roster refresh.

## Alpha.5 UI

- Open all four totem menus. Confirm no counter, no arrows and all categories and choices visible at once; choose each type and clear a slot. Selected choice uses a warm highlighted background.
- Check the 36px element headings align with assigned icons. Compare main window, buttons, settings and popups to FantaTradeOrders. Test screen edges, UI scale, long preset/channel lists (wheel scrolling), and a 40-player raid with more than ten shamans (roster navigation). Verify conflict red outlines, tooltips and settings still work.
