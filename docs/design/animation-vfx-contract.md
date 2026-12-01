# Contract animation và VFX cho nhân vật

## Nguồn sự thật

`SandboxPlayer` và `TraversalMotor` quyết định vị trí, collision, jump budget và state. `PlayerVisuals` đọc `animation_state()` cùng signal `movement_event(kind)`/`landed`/`respawned`. Không có animation callback cấp air jump, gây damage hoặc dịch chuyển nhân vật lên mép.

`AnimatedSprite2D` dùng SpriteFrames tại `data/player/player_frames.tres`. Các frame gốc là SVG 64×80 trong `assets/sprites/player/`; sinh lại bằng `python tools/generate_player_sprites.py`, sau đó import project trong Godot. Không cần thư viện Python ngoài standard library. Generator và asset đều được tạo cho dự án, không dùng ảnh/reference bên ngoài.

## Clip map hiện tại

| Clip | Frame / FPS | Kích hoạt / đồng bộ |
|---|---|---|
| idle | 4 / 5 | Đứng, có chuyển động thở/cape nhẹ |
| run | 6 / 10 | Chạy, tốc độ playback theo vận tốc ngang |
| jump / fall | 2 / 6 mỗi clip | Dấu velocity.y khi ở AIR |
| air_jump | 4 / 16 | Event nhảy thêm, giữ khoảng 240ms |
| wall_grip | 2 / 3 | Bám đứng yên |
| wall_climb | 4 / 8 | Bám và đang di chuyển dọc |
| ledge_hang | 2 / 3 | Neo tay trên mép |
| mantle | 4 / 10 | Frame lấy từ progress physics 400ms |
| wall_jump | 2 / 10 | Event bật khỏi tường |
| dash | 2 / 12 | State DASH |
| attack | 3 / 9 | Frame 0/1/2 theo startup/active/recovery, không tự đặt hit window |
| parry | 2 / 8 | Cửa sổ parry gameplay |
| hurt | 2 / 8 | State HURT |
| dead | 3 / 6 | Chơi một lần, giữ frame cuối |
| land | 2 / 12 | Event landed, chuyển tiếp ngắn khoảng 120ms |

Tổng: 16 clip, 46 frame. Đây là animation vector prototype có pose riêng; chưa là sprite hand-painted/pixel art sản xuất hoặc mocap. Đang dùng một rig nhân vật phi canon, không tự thêm trang phục/phong tục Ê Đê khi chưa xác minh nguồn.

Ưu tiên visual: hurt/dead/attack/parry và traversal hiện tại thắng clip chuyển tiếp như land/air_jump. Flip ở sprite giữ pivot chân và collider. Mantle được đồng bộ với physics, nên đổi FPS clip không đổi thời gian leo hoặc xuyên collider.

## Event → hiệu ứng

| Event / state | Phản hồi hình ảnh |
|---|---|
| jump, wall_jump | Bụi/tia ngắn tại chân |
| air_jump | Vòng mở rộng và hạt tại chân, spin pose |
| wall_grip, ledge_hang | Bụi nhỏ cạnh tay/mặt đá |
| wall_climb | Bụi định kỳ, không spawn mỗi tick |
| mantle | Tia/bụi bắt đầu chuyển động kéo người |
| landed | Bụi tiếp đất và pose nén ngắn |
| dash | Dấu bụi ngắt quãng |
| mantle_blocked, drop | Phản hồi ngắn; không tự thay gameplay |

`scripts/vfx/traversal_burst.gd` vẽ hình học gốc, lifetime 350ms; tối đa 10 effect sống theo visual owner, cadence climb/dash 160ms. Respawn dọn các effect. Pause đóng băng effect; reduced flash giảm alpha, không thêm flash toàn màn hình. Rung camera vẫn do presentation profile/settings quản lý riêng.

Chưa có âm thanh chuyên biệt cho traversal; SFX hit/parry/hurt và boss cue vẫn dùng bus/settings hiện có. Không coi VFX thử nghiệm là đã đạt nghiệm thu về cảm giác lực hoặc tính dễ đọc.

## Quy cách giao asset sản xuất

- Giữ frame canvas/pivot thống nhất; cung cấp foot marker, hand marker và weapon tip cho từng pose quan trọng.
- Trước khi đổi kích thước frame, ghi offset sprite tương ứng; không thay scale actor/collider để vá lệch hình.
- Animation climb/hang phải neo tay theo cạnh địa hình; thử trái/phải và nhiều độ cao. Chốt nhịp bước/tay sau khi đo vận tốc thật.
- Attack cần silhouette startup/active/recovery rõ; không lấy VFX/animation làm nguồn duy nhất của hit.
- Cape/weapon/particle không che điểm đáp hoặc telegraph; reduced effects vẫn truyền đủ thông tin.
- Manifest asset phải có nguồn, tác giả/quyền sử dụng và phiên bản. Asset tự tạo trong lượt này có provenance tại [asset manifest](../asset-manifest.md); không nhập sprite từ game tham chiếu.

Kiểm thử lại theo [checklist nghiệm thu](../playtest-acceptance-checklist.md) khi có bộ asset/màn đại diện phù hợp; các thay đổi này chưa tự mở lại nghiệm thu cảm giác chơi/độ khó toàn game.
