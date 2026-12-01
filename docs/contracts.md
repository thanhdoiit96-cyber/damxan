# Contracts & ownership

Equipment lab: Player có optional `equipment` Node; chỉ scene thử gắn EquipmentTransition. `advance`, `traversal_allowed`, `combat_allowed` gate hành động trước traversal/combat; actor thường không thay behavior. Component không gây damage hoặc điều khiển physics. Lab tắt combat riêng, không serialize loadout vào save. Xem [equipment QA](equipment-attachment-qa.md) cho phạm vi prototype và giới hạn.

## Trạng thái triển khai sandbox

Main scene hiện là guided tutorial. TutorialLesson/TutorialFlow Resource và TutorialProgress local quản lý objective/proof/checkpoint snapshot; level chỉ ghi từ event gameplay thật. Gate chỉ đóng ở bài hiện tại. `mantle_completed` được emit khi physics mantle thành công, khác `mantle` bắt đầu. R giữ bài đã xong; N resets the course; L preserves its session snapshot; no persistent progress save. Các lab độc lập giữ nguyên. Xem `docs/design/guided-tutorial.md` và `docs/tutorial-qa.md`.

Traversal mới: `movement_event(kind: StringName)` và `animation_state()` nối gameplay với PlayerVisuals; State thêm WALL_GRIP/WALL_CLIMB/LEDGE_HANG/MANTLE. TraversalMotor sở hữu probe/anchor và collision-aware mantle. `MovementConfig.extra_jumps=1` cấp một air jump, `climbing_enabled` bật grip trên StaticBody2D group `climbable` (loại AnimatableBody2D). TraversalLayout Resource chứa geometry/checkpoints của nhánh Grove. Xem `docs/design/character-traversal.md`, `docs/design/terrain-and-levels.md`, `docs/design/animation-vfx-contract.md` và `docs/advanced-traversal-qa.md`. Không dùng animation event để gây damage hoặc di chuyển actor.

M4 có `GameSettings` autoload (preferences schema 1), SettingsMenu và CombatPresentation dùng chung. Presentation chỉ nghe signal gameplay; camera nhận `shake_offset`/`shake_applied`, không đổi simulation. Preferences lưu riêng `user://settings.cfg`, chưa phải save tiến trình. Tùy chọn giảm hiệu ứng không xóa telegraph/text. Chi tiết/phạm vi text scale: `docs/presentation-qa.md`.

Boss sandbox có BossConfig/BossPattern Resource và FSM riêng, dùng lại HealthComponent/MeleeCombat. Boss emit phase_changed(phase_number), telegraph_started(pattern_name); phase transition, lethal crossing và retry được kiểm chứng. Scene boss sở hữu checkpoint và HUD; B chuyển scene, E bắt đầu, R retry. Chi tiết: `docs/boss-qa.md`. Boss này không là boss canon.

Encounter hỗn hợp đã có Guard/Brute kế thừa scene, cấu hình riêng. `AttackCoordinator.acquire(actor)`/`release(actor)` giới hạn một telegraph/attack đồng thời, gap 250ms; chỉ áp dụng khi bật encounter bằng F. `start_encounter()`/`leave_encounter()` quản lý checkpoint, reset và bật/tắt brute. `MeleeCombat.combo_window_open()` cung cấp trạng thái cho HUD; presentation không thay đổi hit rules. Bằng chứng: `docs/encounter-qa.md`.

Combo/parry/AI cận chiến đã bổ sung: `MeleeCombat.request_attack(facing)` nhận lệnh nối trong window; `begin(facing)` tiếp tục từ chối khi đang bận. HealthComponent có `parried(event)` và cửa sổ parry theo hướng. Signal `damaged`/`died` ngắt hành động. EnemyConfig và FSM quái dùng các hitbox/damage event chung. Chi tiết và giới hạn: `docs/combo-parry-ai-qa.md`.

Lát combat một đòn đã có AttackData, DamageEvent, HealthComponent, Hurtbox và MeleeCombat; xem `docs/combat-qa.md` để biết quy tắc đang thực thi và các trường Resource chưa hỗ trợ. Các interface còn lại bên dưới tiếp tục là thiết kế tương lai.

Repo mới đề xuất: scenes/player, scenes/enemies, scenes/bosses, scenes/levels, scenes/ui, scenes/vfx; scripts/components, scripts/services; data/attacks, data/enemies, data/levels; assets/{sprites,audio,shaders}; tests/. Repo hiện hữu ưu tiên convention đang có.
## Interfaces (thiết kế, chưa phải code)
- AttackData Resource: id, damage, startup_s, active_s, recovery_s, knockback, cancel_windows, multi_hit_interval_s, stamina_cost.
- DamageEvent: attack_instance_id, source_id, target_id, damage, direction, tags. HealthComponent nhận event, kiểm tra i-frame và dedup, emit damaged(event), died().
- Player states: idle/run/air/dash/attack/parry/hurt/dead. Dead > hurt > action > locomotion; interruption theo bảng cancel. Không để animation callback là nguồn duy nhất của damage.
- Input actions: move_left, move_right, jump, dash, attack, parry, interact, pause. Remap keyboard/controller; clear buffer khi pause/death.
- Collision layers đề xuất: 1 world, 2 player body, 3 enemy body, 4 player hitbox, 5 enemy hitbox, 6 player hurtbox, 7 enemy hurtbox, 8 interactable. Mask explicit; kiểm tra project hiện tại trước khi áp dụng.
- Level manifest: chapter_id, level_id, entry_id, checkpoint_ids, required_abilities, exit_ids, story_trigger_ids, encounter_ids, secret_ids. IDs ổn định.
- Save v1: schema_version, chapter_id, checkpoint_id, unlocked_abilities, story_flags, claimed_reward_ids, settings. Không serialize node reference. Validate ID khi load.
- Presentation events: attack_started, hit_confirmed, parry_success, landed, boss_phase_changed. VFX/audio/camera subscribe; không tự gây damage.
- Ownership: controller sở hữu movement; combat sở hữu hit rules; enemy/boss sở hữu AI; level sở hữu layout; narrative sở hữu canon; save sở hữu persistence; QA xác nhận integration. Thay đổi contract cần cập nhật caller và test.

## Opponent visuals

Keyboard input update: `InputBindings` owns two physical keyboard keys per custom action, validates conflicts/reserved keys, persists schema 1 in `user://controls.cfg`, and updates InputMap without removing non-keyboard events. SettingsMenu captures keys only while paused; Esc cancels capture, P/Esc remain available for menus. Default reset preserves progress/audio settings. HUD hints resolve primary bindings. See `docs/keybindings-qa.md`.

`opponent_visuals.gd` is a child Node2D inherited by Guard/Brute and attached to boss. It reads actor state, facing, velocity and phase, hides the legacy Body, and draws the original vector puppet. No animation callback drives damage or motion. Parent pause freezes animation; the next refresh reflects death/reset directly. See `docs/opponent-presentation-qa.md`.

## Recovery contracts

Persistence update: `RunSession.persist/load_progress/validate_save` implement schema 1 JSON under `user://progress-v1.json` with temp/backup replacement and canonical IDs. Tutorial stores at lesson/checkpoint/completion changes. Headless autoload persistence is disabled for isolated regression runs. This supersedes the in-memory-only limitation below; see `docs/progress-save-qa.md`.

RunSession owns whitelisted destinations, unlocks and plain-data tutorial snapshots in memory. No Node references or disk progress writes. TutorialProgress.visit validates the unlock frontier and preserves unique completion history. Checkpoints resolve through authored IDs; unknown IDs fall back to safe entry and clear stale proof.

Player.fail calls idempotent HealthComponent.defeat, including environmental falls. FailureMenu pauses simulation and calls level recovery_options, store_recovery_state, retry_from_failure and recover_to. Backends validate unlocks independently from disabled buttons. Respawn cancels pending menu timers. Esc cannot resume a dead player; nested settings restore modal focus and pause.
