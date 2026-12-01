# M4 — HUD, feedback và tùy chọn hỗ trợ

Ngày: 2026-12-01. Godot 4.7.2, Windows, physics 60 Hz. Đây là lát nền presentation của M4, chưa phải art/animation sản xuất.

## Cách dùng

Trong cả sandbox movement/encounter và boss, nhấn **P** mở cài đặt. Gameplay tự tạm dừng. Tab hoặc Up/Down chuyển focus; Left/Right chỉnh slider; Space/Enter chọn checkbox/nút; OptionButton dùng phím để chọn cỡ chữ. P hoặc Esc đóng menu. Nếu đã pause từ trước khi mở cài đặt, đóng menu vẫn giữ pause đó.

Các tùy chọn:

- SFX volume và mute: áp dụng bus SFX chung, gồm âm telegraph boss và âm feedback.
- Reduced flash: giảm độ sáng impact marker và phản hồi hurt, bỏ flash sáng trên dummy; vẫn giữ nhãn, telegraph và thông tin combat.
- Disable camera shake: tắt rung presentation ngay lập tức, không đổi camera follow hoặc hit rules.
- Text 100/125/150%: áp dụng menu cài đặt và HUD feedback mới. Chưa scale toàn bộ nhãn debug/world và HUD cũ.

Thiết lập được lưu tự động vào `user://settings.cfg`, schema version 1; dùng chung qua các scene. Nếu không ghi được, giá trị vẫn áp dụng trong phiên và menu ghi rõ “Applied this session; save unavailable”. File thiếu/hỏng hoặc schema không hỗ trợ quay về mặc định; chưa có migration cho schema tương lai. Đây là lưu preference, chưa phải save tiến trình game.

## Feedback mới

- Thanh HP người chơi có số máu; thanh cooldown dash/parry kèm READY hoặc thời gian còn lại.
- HIT, PARRY SUCCESS và HURT có text riêng, impact marker và tone procedural riêng; không phụ thuộc màu hoặc âm thanh đơn lẻ.
- Rung camera có biên độ tối đa theo Resource, giảm dần rồi trở về 0; không cộng dồn rung. Tắt rung/pause/respawn xóa offset presentation.
- Marker tự hết hạn; respawn dọn marker/message/audio. Feedback không gọi receive damage và không thay đổi timing/FSM.
- Không tạo flash toàn màn hình, không thêm hitstop hoặc thay Engine.time_scale trong lát này.

## Cấu trúc và interface

- `GameSettings` autoload tại `scripts/services/game_settings.gd`: shared preference là lý do dùng singleton; `set_option(key, value, persist)`, `load_settings()`, `save_settings()`, signal `changed`.
- `scripts/ui/settings_menu.gd`: CanvasLayer dùng chung, quản lý focus và giữ trạng thái pause trước khi mở.
- `scripts/ui/combat_presentation.gd`: nghe `hit_confirmed`, `damaged`, `parried`, `respawned`; sở hữu HUD/message/marker/audio/rung.
- `scripts/ui/impact_marker.gd`: hình học placeholder tự vẽ, không asset bên ngoài.
- `scripts/resources/feedback_profile.gd` và `data/presentation/default_feedback.tres`: duration/biên độ/radius.
- Camera nhận metadata `shake_offset`; follow camera tách look-ahead gốc khỏi phần rung, static camera của boss dùng cùng contract. `shake_applied` phục vụ xóa offset khi pause/tắt rung.
- Player/dummy đọc preference ở phần đổi màu presentation; simulation movement/combat giữ nguyên.

Âm feedback là tone sine PCM 16-bit tự tạo, amplitude thấp và có envelope; không gán nguồn văn hóa, không dùng asset có license không rõ. Headless không phát playback; resource và routing vẫn được kiểm tra. Chưa nghiệm thu chất lượng âm thanh bằng nghe trực tiếp.

## Kiểm thử thực chạy

Executable Godot console, từ root: `--headless --fixed-fps 60 --quit-after 10000 --path . --script res://tests/<script>.gd --log-file .godot/m4-<script>.log`.

| Script | Kết quả |
|---|---|
| presentation_regression | 29 PASS, 0 FAIL |
| boss_regression | 22 PASS, 0 FAIL |
| boss_navigation | 8 PASS, 0 FAIL |
| encounter_regression | 23 PASS, 0 FAIL |
| combo_ai_regression | 27 PASS, 0 FAIL |
| combat_regression | 19 PASS, 0 FAIL |
| movement_regression | 17 PASS, 0 FAIL |
| sandbox_smoke | PASS |
| boss_playthrough | PASS, 777 tick, HP tối thiểu 100, chuyển phase một lần |
| encounter_playthrough | PASS, 704 tick, người chơi còn 5 HP |

Tổng **145 kiểm tra regression PASS**; tất cả script exit 0, không script/runtime error hoặc cảnh báo rò object trong các lượt cuối. Kết quả playthrough giữ nguyên so với trước khi thêm presentation.

29 kiểm tra mới bao phủ lưu/đọc settings; volume/mute; dữ liệu sai/NaN/key lạ/schema không hỗ trợ; giới hạn volume; save lỗi vẫn giữ setting phiên; P/Esc; focus bằng Tab và checkbox Space; panel ở cỡ chữ 150%; giữ trạng thái pause cũ; presentation không gây damage; text/impact hit; biên độ rung; tắt rung; giảm flash; giữ thông tin text; dọn marker hết hạn; parry/hurt khác nhau; respawn dọn feedback; text scale; thông báo save lỗi.

Kiểm thử ghi preference vào `res://.godot/test-accessibility.cfg`, không ghi đè setting thật của người dùng. Chưa xác minh khả năng ghi `user://` trên môi trường đóng gói thực tế; lỗi quyền ghi có fallback hiển thị trong menu.

## Ảnh kiểm tra

Đã render bằng Intel UHD Graphics 630, OpenGL Compatibility, xem ảnh 1280×720 ở text scale 150%:

- [Menu settings](evidence/settings.png): panel nền đặc, nội dung không tràn; menu dùng chung hai scene.
- [HUD feedback](evidence/feedback-hud.png): HP/cooldown và HIT hiển thị riêng với telegraph/HUD boss.

Tool `tools/capture_presentation.gd` dựng frame có kiểm soát để chụp; event HIT trong ảnh là event trình bày thử, không phải bằng chứng hit gây damage. Không dùng ảnh này để kết luận cảm giác chơi hoặc độ khó. Tool không lưu đè preference người dùng.

Import editor exit 0, `git diff --check` exit 0. Môi trường vẫn báo kho chứng chỉ Windows không đọc được và editor settings ngoài workspace không ghi được. Các lỗi compile/lifecycle phát hiện khi tích hợp đã sửa trước lượt kiểm thử cuối.

## Phạm vi tiếp theo

M4 IN_PROGRESS. Chưa có art/animation nhân vật sản xuất, level art, particle/shader sản xuất, controller/remap, phụ đề hoặc save tiến trình. Text scale hiện có phạm vi giới hạn như trên; không tuyên bố hoàn tất accessibility toàn game.

Cảm giác chơi/độ khó tiếp tục **DEFERRED** theo [checklist nghiệm thu](playtest-acceptance-checklist.md). Bước tiếp theo là tạo màn đại diện không truyện và pipeline nhân vật/animation/VFX cụ thể, rồi mới mở lại các mục đủ điều kiện. Canon vẫn BLOCKED_CANON cho phần nội dung chương.
