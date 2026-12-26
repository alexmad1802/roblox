# Last Light: Outpost

An original Roblox survival prototype inspired by the *genre* of open-world scavenging games. It does not reuse Apocalypse Rising 2 assets, map, name, or code.

## Play in Roblox Studio

1. Download `LastLightOutpost.rbxlx` from this repository.
2. Open Roblox Studio → **File → Open from File** → select the place.
3. Click **Play** (F5). Scavenge crates with E, evade or fight infected, and keep food/water above zero.
4. Equip a hatchet or pistol using the default Roblox backpack hotkeys (1/2); click to attack. Use F for bandages, G to eat food, H to drink water.

This is a local Studio prototype, not a published Roblox experience. It does not save progress or include vehicles, squads, PVP, or mobile controls. The static map is visible in Edit mode; infected and loot are created at runtime. To edit the gameplay, change the files in `src/` and regenerate the place using `python3 tools/build_place.py` (Python 3 standard library only). Do not edit the generated `.rbxlx` by hand.
