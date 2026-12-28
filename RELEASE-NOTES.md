# BlackReach Star Citizen Graphics Configurator — v0.2.0 preview

## Changes
- Separate desktop and immersive VR graphics profiles; Quality, Balanced and Performance starting points.
- Local CPU, GPU, RAM and OpenXR runtime scan with heuristic recommendations.
- Explicit target paths, profile and CVar previews, validated writes to the selected installation and read-back verification.
- Per-installation backups, restore controls, saved presets, and a receipt to detect later configuration changes.
- Windows 10/11 per-user script installer and portable mode; no DLL injection, hooks, game controls or telemetry modifications.

## Install
Extract the entire ZIP and run `Setup.cmd`, or run `Launch.cmd` for portable mode. Close Star Citizen before modifying files. Scripts are unsigned and use process-only PowerShell execution-policy bypass; installer runs bundled synthetic-file checks when the game is closed.

## Known limitations
This is a community development preview, not an official CIG tool. Candidate CVar tier mappings and hardware recommendations are not measured or confirmed for the current LIVE game; use captured in-game values for verified-only operation. The application does not change NVIDIA, Pimax or VectorXR settings. GUI, physical hardware, actual game acceptance and performance are not verified by Windows fixture tests. See README and Sources for details.

**SHA-256 of the supplied ZIP:** `140bb560a87039b22c4069912b1014812f97d1027bcecf0a2d2701a8de4c3a34`
