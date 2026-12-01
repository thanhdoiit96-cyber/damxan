# Dam Xan - Godot 2D scaffold

Open project.godot in Godot 4.7.2 and press F5 to run the movement sandbox.
A/D or arrow keys: move. Space: jump. Shift: dash. R: respawn. Esc: pause/resume.
All sandbox visuals are original geometric placeholders with no chapter content.

## Structure

- scenes/player: reusable CharacterBody2D scene, foot pivot and collision.
- scenes/levels/sandbox: runnable main scene.
- scenes/levels/chapters: reserved until approved canon is available.
- scenes/enemies, bosses, ui, vfx: reserved feature scenes.
- scripts/player, camera, levels: simulation and presentation scripts.
- scripts/resources: typed Resource definitions.
- scripts/components, services: reserved shared modules.
- data/player: editable movement tuning Resource.
- data/attacks, enemies, levels: reserved content data.
- assets/sprites, audio, shaders: reserved licensed assets.
- tests: headless integration smoke test.
- tools: reserved project tooling.
- docs: source specifications, contracts, roadmap, canon register, QA and ADR.

Reserved directories contain .gitkeep only. Combat, enemies, save, controller support and input remapping are not implemented.
Original skill payloads remain in the source Downloads folder, loaded into session context only.
See docs/setup-report.md for verification and limitations.

Movement QA and latest evidence: docs/movement-qa.md.
