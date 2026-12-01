# Double jump, bám/leo, mantle và Grove — báo cáo triển khai

Ngày: 2026-12-01. Godot 4.7.2, Windows, physics 60 Hz. Đây là mở rộng prototype, không phải chương truyện hoặc bộ asset nhân vật đã duyệt.

## Chạy thử

Mở project.godot và nhấn F5 vào tutorial; nhấn **L** vào laboratory, rồi **T** để thử riêng nhánh Grove. Khu kiểm thử cũ vẫn ở đầu map.

- Space → nhả → Space: nhảy đôi. Chỉ có một lần nhảy thêm.
- Giữ C gần mặt đá có dấu bám: bám. W/S hoặc Up/Down: leo lên/xuống.
- Space trên tường: bật ngược khỏi tường. Giữ C ở mép rồi W hoặc Space: trèo lên.
- Nhả C để buông tường/mép; S ở mép cũng buông. Mantle đã bắt đầu là động tác 400ms, không dừng chỉ vì nhả C.
- Cờ trên bệ nghỉ là checkpoint tự kích hoạt khi đứng đúng bề mặt. R về checkpoint; E về khu thử cũ; B mở boss tutorial; P mở settings.

Nhánh dài từ x=3200 tới x=6800 có sân vào, bậc cao, vách leo, sàn hồi phục, bệ nghỉ, hai checkpoint và vùng hoàn tất. Các platform/checkpoint được author trong `data/levels/traversal_grove.tres`. Có nền rừng/đồi nhiều lớp, vân đá, moss, dây leo và dấu tay bám. Sàn hồi phục phía dưới giúp thử lại đường lên, không là hành lang đi xuyên qua mọi cột.

## Nhân vật và hiệu ứng

Đã thay hình chữ nhật bằng rig vector phi canon, **46 frame SVG gốc / 16 clip AnimatedSprite2D**. Có pose riêng cho nhảy đôi, bám tường, leo, treo mép, mantle, wall jump và các trạng thái movement/combat cũ. Animation nhận state/event physics; không quyết định hit hoặc dịch chuyển gameplay. Mantle và attack frame đồng bộ trực tiếp với progress/phase tương ứng.

Hiệu ứng bụi tiếp đất, bụi tay trên vách, vòng nhảy đôi và dust dash tự hết hạn, có giới hạn số lượng. Reduced flash cập nhật cả effect đang sống. Respawn dọn effect/clip chuyển tiếp. HUD có số air jump còn lại và thông báo khi không đủ headroom; thêm nền tối cho vùng HP/cooldown để đọc trên nền map mới.

## Tệp chính

| Phần | Tệp |
|---|---|
| Simulation | scripts/player/player_controller.gd, traversal_motor.gd |
| Tuning | scripts/resources/movement_config.gd, data/player/default_movement.tres |
| Animation | scripts/player/player_visuals.gd, data/player/player_frames.tres, assets/sprites/player/*.svg |
| Asset generator | tools/generate_player_sprites.py |
| VFX | scripts/vfx/traversal_burst.gd |
| Map data | scripts/resources/traversal_layout.gd, data/levels/traversal_grove.tres |
| Map/presentation | scripts/levels/movement_sandbox.gd, terrain_piece.gd, forest_backdrop.gd |
| Scene/input/HUD | scenes/player/player.tscn, scenes/levels/sandbox/movement_sandbox.tscn, project.godot, scripts/ui/combat_presentation.gd |

## Kiểm thử thực chạy

Từ root, executable Godot console: `--headless --fixed-fps 60 --quit-after 10000 --path . --script res://tests/<script>.gd --log-file .godot/<name>.log`.

| Script | Kết quả |
|---|---|
| advanced_traversal_regression | 37 PASS, 0 FAIL |
| traversal_regression | 5 PASS, 0 FAIL |
| movement_regression | 17 PASS, 0 FAIL; profile cũ extra_jumps=0 để giữ coverage nhảy đơn |
| combo_ai_regression | 27 PASS, 0 FAIL |
| encounter_regression | 23 PASS, 0 FAIL |
| combat_regression | 19 PASS, 0 FAIL |
| boss_regression | 22 PASS, 0 FAIL |
| boss_navigation | 8 PASS, 0 FAIL |
| presentation_regression | 29 PASS, 0 FAIL |
| sandbox_smoke | PASS |
| grove_playthrough | PASS, 784 tick, tới exit, checkpoint canopy_rest |
| boss_playthrough | PASS, 777 tick, người chơi còn 100 HP |
| encounter_playthrough | PASS, 704 tick, người chơi còn 5 HP |
| traversal_metrics | Single: 112.1px cao / 186.4px ngang; double: 206.2px cao / 312px ngang |

Tổng **187 regression PASS**, cộng smoke và ba input-only playthrough. Các số đo là mô phỏng fixed-fps, không phải benchmark hiệu năng. Bot Grove chỉ dùng input sau khi vào checkpoint bằng start_traversal; không sửa transform, state hoặc jump budget giữa tuyến. Bot có dùng jump/air jump/wall grip/wall jump/ledge hang/mantle, đi qua các bệ chính và chọn đường không cần bệ tùy chọn cuối. Test checkpoint và từng cơ chế còn có các fixture/vị trí đầu vào cô lập riêng.

37 kiểm tra mới bao phủ ngân sách nhảy/refill/chặn lần thứ ba; grip/giữ y/leo lên/xuống/wall jump; bắt mép và neo tay; headroom/mantle/blocked hint; buông; bề mặt không tag; pause/resume/fresh input; hurt; mirror trái/phải; vật cản xuất hiện giữa mantle; không hồi jump chỉ vì grip; không giữ coyote cũ sau khi leo lâu; phá hủy mặt bám; loại moving surface; entry/rest checkpoint/retry/exit; 16 clip; spawn VFX/giảm flash/dọn effect.

## Render

Đã chạy renderer OpenGL Compatibility trên Intel UHD Graphics 630, chụp và xem các frame 1280×720 bằng `tools/capture_traversal.gd`:

- [Tổng quan Grove](evidence/grove-overview.png)
- [Nhảy đôi](evidence/air-jump.png)
- [Leo vách](evidence/wall-climb.png)
- [Bám mép](evidence/ledge-hang.png)
- [Mantle](evidence/mantle.png)

Tool đặt vị trí ban đầu cho các khung hình trình bày rồi dùng input; đây là ảnh kiểm tra pose/terrain/HUD, không thay cho test input-only xuyên tuyến. Đã chỉnh nền HUD và giảm banding của sky để thông tin đọc được trên map mới.

Import editor exit 0, không lỗi parser trong lượt cuối; `git diff --check` được chạy. Cảnh báo kho chứng chỉ Windows và quyền lưu editor settings ngoài workspace vẫn còn. Không có script/runtime error hoặc rò object trong các lượt kiểm thử cuối.

## Thiết kế và giới hạn

Tài liệu thiết kế:

- [Nhân vật, collider/pivot và budget di chuyển](design/character-traversal.md)
- [Địa hình, vật liệu bám và graph màn](design/terrain-and-levels.md)
- [Animation/VFX contract](design/animation-vfx-contract.md)
- [Nguồn gốc asset](asset-manifest.md)

Chỉ grip/mantle static terrain có group `climbable`; chưa neo vào moving platform. Climb chưa có stamina. Checkpoint chỉ trong phiên, chưa lưu tiến trình. Chưa có controller/remap cho các action mới. Rig, môi trường và VFX vẫn là prototype vector, chưa là art sản xuất hoặc thiết kế văn hóa được xác minh. Chưa profiling FPS hoặc nghiệm thu chất lượng animation/độ khó bằng người.

Nghiệm thu cảm giác chơi/độ khó vẫn theo [checklist đã hoãn](playtest-acceptance-checklist.md); các tính năng và ảnh này không tự đánh dấu PASS cho trải nghiệm hoàn chỉnh. Boss hiện tại tiếp tục là tutorial. Canon tám chương vẫn BLOCKED_CANON.
