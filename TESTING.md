# Alpha 1 runtime checklist

1. Close the game. Clone dev into Interface/AddOns/FantaRaidTotems. Restart client and enable addon.
2. Run /console scriptErrors 1, /rtt debug and /rtt. Record client build/TOC and errors.
3. On a shaman, verify the self row, localized names/icons, click each element and choose a totem or None. On a non-shaman solo, verify empty state.
4. Save, rename, load, update and delete a preset. Verify /reload and persistence.
5. Join a party/raid with shamans, verify subgroup and roster changes, choose Earth Shield target or main tank (raid). Test manual inspect within range, and automatic inspection in an instance.
6. Have a second player install the same build. Verify both see compatibility dots and that a Send click transmits all four assignments and target to the other client. Test clear assignment and names with realm suffixes. Test public group chat and whisper fallback with a player without addon. Capture blocked messages or error texts.
7. On a shaman, choose known spells. Click Apply to self with macro enabled, inspect FantaRTT macro body. Enable one native Call page, click Apply, check actual native totem bar (including ranks). Test three pages only when learned. Do not cast automatically.
8. Enter combat; attempt Send, Apply, and Inspect. Expect refusal, no blocked-action popup, no taint; after leaving combat refresh and repeat.
9. Verify /reload and cold restart with settings. Test /rtt debug. Legacy TotemTimers and interoperability require separate two-client tests.

## Alpha 2 minimap checklist

- Fully restart WoW after updating the TOC. With no icon collector, confirm the icon appears, left click toggles the window, hover shows a tooltip, and dragging saves position through /reload.
- Enable your minimap button collector, reload, confirm exactly one icon in the drawer and no extra icon left on the minimap. Test clicks and tooltip inside the drawer, then disable the collector and restart to check the standalone icon returns.
- /rtt debug reports `minimap LibDBIcon-1.0` or `minimap native: FantaRaidTotemsMinimapButton`. Test with and without shared libraries; no library installation is mandatory.
