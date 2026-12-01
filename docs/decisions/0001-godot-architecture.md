# ADR 0001: Godot 2D scaffold

Accepted for M0/M1 scaffold. Preserve existing Godot 4.7 features and Compatibility renderer. Installed executable: 4.7.2. No engine upgrade or dependencies. Logical viewport: 1920x1080. Window override: 1280x720. Physics: 60 Hz.

Composition: MovementSandbox contains Player, CameraRig and HUD. Player owns movement state; camera reads player state and listens to respawn; MovementConfig Resource owns tuning. No autoload needed.

Player body uses collision layer 2/mask 1. World uses layer 1/mask 2. Eight layer names follow contracts.md. All contract input actions exist; only movement, jump, dash, pause and restart have behavior. Keyboard only for this scaffold.

Movement includes acceleration, deceleration, 100ms coyote, 120ms buffer, jump cut and dash cooldown. Dash has no invulnerability. Pause/respawn clear input buffers. Camera includes smoothing, look-ahead, bounds and respawn snap.

Sandbox geometry is generated at runtime for testing only. Future production levels should use authored scenes/TileMapLayer and stable manifest IDs. Future module folders contain no fake implementation.

Canon CH01-CH08 remains BLOCKED_CANON. No chapter story, boss identity or cultural claims are invented. Combat/save interfaces remain design-only in contracts.md.

Ownership: godot-architecture for composition; player-controller for movement; camera-feel for camera; QA for verification. M1 requires manual movement acceptance before M2. No claim of 60 FPS without profiling.
