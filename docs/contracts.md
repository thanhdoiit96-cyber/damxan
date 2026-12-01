# Contracts & ownership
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
