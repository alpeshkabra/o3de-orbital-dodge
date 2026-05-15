# Orbital Dodge O3DE

Orbital Dodge O3DE is a tiny script-only Open 3D Engine game project. The player snaps between three lanes while hazards stream toward the camera. Survive, score on every avoided hazard, and restart instantly after a crash.

The project is intentionally small: O3DE project metadata, Lua gameplay, setup notes, and remote repository metadata so it can be shared as a compact example.

## What is included

- `project.json` configured as an O3DE script-only project.
- `Assets/Scripts/OrbitalDodge/OrbitalDodgeGame.lua` with the lane movement, hazard loop, scoring, health, restart, and optional UI text updates.
- `Code/enabled_gems.cmake` with common prebuilt gems used by the setup, including Lua scripting, input, UI, White Box prototyping, PhysX, and Atom rendering support.
- `repo.json` metadata for sharing the project through an O3DE remote repository URL.

## Requirements

- O3DE 24.09 or newer. Script-only projects were added for quick-start workflows and avoid custom C++ compilation.
- A prebuilt O3DE engine install with the listed gems available.
- CMake/Ninja or another O3DE-supported build system if you want to configure the script-only launcher.

## Import locally

From an O3DE engine checkout or install:

```powershell
scripts\o3de.bat register -pp C:\path\to\o3de-orbital-dodge --engine-path C:\path\to\o3de
```

Or add the GitHub repository as a remote O3DE repository after it is published:

```powershell
scripts\o3de.bat register --repo-uri https://github.com/alpeshkabra/o3de-orbital-dodge.git
```

Then open `OrbitalDodgeO3DE` in Project Manager or configure it from the project root:

```powershell
cmake -B build/windows -S . -G "Ninja Multi-Config" -DO3DE_ENGINE_PATH=C:\path\to\o3de
cmake --build build/windows --target OrbitalDodgeO3DE.GameLauncher Editor --config profile
```

## Create the playable level

Follow [docs/SceneSetup.md](docs/SceneSetup.md) to create the simple O3DE level, add the Lua script component, and wire the input events:

- `MoveLeft`
- `MoveRight`
- `Restart`

The gameplay script uses regular O3DE component entity buses, so the level can be built from primitive White Box or Shape entities without importing art assets.

## License

MIT. See [LICENSE](LICENSE).
