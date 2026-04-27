# Device Frame Asset Instructions

LaunchFrame supports optional official Apple bezel overlays as local assets.
No official assets are bundled by default.

Expected asset names in `Assets.xcassets` for model-specific mapping:
- `OfficialIPhone17Bezel`
- `OfficialIPhone17ProBezel`
- `OfficialIPhone17ProMaxBezel`
- `OfficialIPhone17AirBezel`
- `OfficialIPadPro11Bezel`
- `OfficialIPadPro13Bezel`

How to add manually:
1. Create image sets in `Assets.xcassets` with the exact names above.
2. Add locally sourced bezel PNG files (transparent background recommended).
3. Keep official bezel shape/proportions unchanged.
4. Ensure legal usage follows Apple brand and asset guidelines.

Runtime behavior:
- If an auto-matched official asset exists, it is used.
- If missing, LaunchFrame falls back to a generic frame.
- Missing official assets log a subtle debug message only.
