# BlackReach Graphics Configurator — v0.2.1 preview

## Changes
- Setup creates a **BlackReach Graphics Configurator** desktop shortcut with a custom icon.
- Uses the Windows Desktop known folder, including redirected desktops.
- The desktop shortcut opens the installed GUI, not Setup. Start menu shortcuts remain.
- Uninstallation removes the application shortcut and icon, retaining user data and backups.
- Graphics profiles and optimisation logic are unchanged from v0.2.0.

## Install or update
Close Star Citizen and the configurator. Extract the entire ZIP and run `Setup.cmd` once. Launch future sessions from your desktop icon. Existing presets and backups are preserved. Windows PowerShell 5.1; no administrator privileges required. Unsigned script installer, process-only execution-policy bypass.

## Limitations
Preview release, not an official CIG tool. Numerical tier mappings and hardware recommendations have not been verified against all LIVE builds. The Windows CI checks synthetic fixtures and verifies desktop shortcut creation and its target, not actual game performance or physical VR hardware. NVIDIA, Pimax and VectorXR settings remain manual.

SHA-256: `865dc511e6aa08bb9f6b3a4bedc4a7e2419a12eca6ed6a43069005d6cc72bbbe`
