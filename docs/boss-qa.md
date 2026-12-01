# M3 — Boss sandbox hai phase

Ngày chạy: 2026-12-01. Windows, Godot 4.7.2, physics 60 Hz. Boss là hình học placeholder độc lập với canon, không có tên/nhân vật/văn hóa được gán cho tám chương.

## Cách chơi

F5 chạy dự án; B từ sandbox mở đấu trường boss. E bắt đầu trận từ checkpoint. J đánh/combo, K parry, A/D đi, Space nhảy, Shift dash. R khôi phục người chơi và boss tại checkpoint, B trở lại movement. Esc pause; không chuyển scene khi đang pause.

Boss có 300 HP. Dưới hoặc bằng 50% HP, chuyển sang phase 2 đúng một lần, trong 1 giây. Transition hủy đòn và tạm không nhận damage. Hit lethal đi thẳng tới DEAD thay vì chuyển phase. R giữa transition hoặc sau khi chết xóa phase, timer, pattern index, HP và input cũ.

Boss chưa bắt đầu không thể bị đánh mất máu. Khi người chơi chết, boss hủy đòn và dừng chờ retry. Boss chỉ bị ngắt đòn bởi parry, phase transition, pause hoặc death; hit thường không gây stagger. Parry phía trước mở khoảng choáng 1 giây để phản công. Pause hủy đòn đang báo/đánh và cho boss bước vào recovery để tránh hit tức thì lúc resume.

## Pattern matrix

| Phase | Pattern | Telegraph | Startup/active/recovery nội bộ | Khoảng nghỉ bổ sung | Damage | Chuyển động |
|---|---|---|---|---|---|---|
| 1 | SLOW_SWEEP | 800ms | 50/120/200ms | 1100ms | 20 | Đứng tại chỗ |
| 2, lượt lẻ | FAST_SWEEP | 600ms | 50/120/200ms | 950ms | 20 | Đứng tại chỗ |
| 2, lượt chẵn | LUNGE | 850ms | 50/180/200ms | 1100ms | 25 | Lao 220px/s trong active |

Không RNG. Hướng đánh khóa từ lúc telegraph; người chơi có thể tránh tầm đánh, nhảy/di chuyển hoặc parry. Khoảng nghỉ là safe window để phản công. Boss có giới hạn arena và collider tường; camera cố định để toàn đấu trường nằm trong khung hình 1920×1080 logical.

## Implementation

- `scripts/bosses/sandbox_boss.gd`: FSM dormant/chase/telegraph/attack/recover/stagger/transition/dead; signal phase_changed và telegraph_started.
- `scripts/resources/boss_config.gd`, `boss_pattern.gd`, `data/bosses/*.tres`, `data/attacks/boss_*.tres`: pattern và tuning.
- `scenes/bosses/sandbox_boss.tscn`: body/hurtbox/health/combat composition dùng lại component hiện hữu.
- `scenes/levels/sandbox/boss_sandbox.tscn`, `scripts/levels/boss_sandbox.gd`: checkpoint, scene navigation, HUD, pause/retry và arena.
- Input action `boss_sandbox` gán B; chỉ thêm điểm mở scene vào sandbox cũ.

Telegraph có line hướng đánh, thanh tiến độ, label pattern/state và âm báo procedural 100ms. Âm báo là tone sine tự tạo 660Hz, không phải nhạc cụ/văn hóa tham chiếu; PCM 16-bit có envelope, amplitude thấp, qua bus SFX. Logic physics không phụ thuộc audio. Headless không phát playback để tránh rò playback của audio backend khi chạy fixed-fps quá nhanh. Chưa có menu volume/mute hoặc lưu setting âm thanh.

## Bằng chứng thực chạy

Godot console từ root, `--path . --headless --fixed-fps 60`, log vào `.godot/`:

| Script | Kết quả |
|---|---|
| tests/boss_regression.gd | 22 PASS, 0 FAIL |
| tests/boss_navigation.gd | 8 PASS, 0 FAIL |
| tests/encounter_regression.gd | 23 PASS, 0 FAIL |
| tests/combo_ai_regression.gd | 27 PASS, 0 FAIL |
| tests/combat_regression.gd | 19 PASS, 0 FAIL |
| tests/movement_regression.gd | 17 PASS, 0 FAIL |
| tests/sandbox_smoke.gd | PASS |
| tests/boss_playthrough.gd | PASS: 777 tick, HP tối thiểu 100, boss 0 HP, một lần chuyển phase |
| tests/encounter_playthrough.gd | PASS: 704 tick, người chơi còn 5 HP |

Tổng 116 kiểm tra regression PASS. Mọi script exit 0. Import editor exit 0, không parser error. `git diff --check` exit 0, có cảnh báo chuẩn hóa CRLF/LF.

Hai playthrough chỉ dùng input sau khởi tạo/start trận: không ép damage, HP, AI state hoặc transform để thắng. Boss playthrough xác nhận đường thắng không nhận damage cho bot này. Đây là mô phỏng fixed-fps, không phải benchmark FPS hoặc nghiệm thu độ khó bằng người. Các unit/scenario test riêng có dùng API để cô lập threshold, retry và death.

22 kiểm tra boss bao gồm dormant, start, threshold, transition một lần, invulnerability, pause transition, exit transition, thứ tự pattern phase 2, reset checkpoint, retry giữa transition, lethal crossing, death không hit muộn, telegraph không damage, cue resource/SFX, pause ngắt đòn, parry và arena bounds. Navigation kiểm tra B vào/ra, E bắt đầu, Esc pause/resume, R retry và chặn B khi pause.

## Render và giới hạn

Đã chạy renderer OpenGL Compatibility trên Intel UHD Graphics 630, chụp và xem [boss.png](evidence/boss.png) qua `tools/capture_boss.gd`. Frame telegraph có kiểm soát, dừng simulation để chụp; không phải ảnh chơi tay. Thanh máu, HUD, nhân vật và telegraph không chồng chữ trong ảnh 1280×720 này.

Môi trường vẫn báo kho chứng chỉ Windows không đọc được, editor settings ngoài workspace không ghi được; renderer có cảnh báo shader cache. PNG được lưu thành công. Lượt headless cuối không còn cảnh báo rò audio playback sau khi tách playback khỏi headless.

M3: IN_PROGRESS, phần triển khai và kiểm chứng tự động đã xong, còn nghiệm thu tương tác. M1/M2 cũng chưa được đánh dấu PASS toàn bộ thay người chơi. Canon vẫn BLOCKED_CANON. Chưa có animation/asset sản xuất, nghe kiểm tra âm thanh, controller/remap, save, export hoặc profiling. Không tuyên bố hoàn thành game hoặc đạt 60 FPS.

Cập nhật quyết định ngày 2026-12-01: người dùng hoãn nghiệm thu cảm giác chơi/độ khó đến khi có màn chơi, nhân vật và hiệu ứng cụ thể. Tiếp tục M4 về presentation/HUD/feedback/accessibility; phần nghiệm thu được theo dõi ở [checklist riêng](playtest-acceptance-checklist.md), không chặn bước phát triển này và không được tự coi là PASS.
