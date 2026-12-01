# M2 — Hai archetype và encounter hỗn hợp

Ngày: 2026-12-01. Windows, Godot 4.7.2, physics 60 Hz. Trạng thái: đã triển khai và kiểm chứng tự động; chưa nghiệm thu cảm giác chơi bằng người.

## Chơi thử

Mở project.godot và nhấn F5. F bắt đầu hoặc làm mới encounter hai quái. R thử lại tại checkpoint đấu trường; E thoát về khu movement. E ở chế độ ban đầu vẫn vào/ra khu một quái như trước. J đánh/nối combo, K parry, Esc pause.

Hạ cả hai quái để hiện ENCOUNTER CLEAR. Không có thưởng, save hoặc story flag. Đây là sandbox độc lập canon.

## Encounter table

| ID sandbox | Scene | HP | Damage | Telegraph | Hành vi |
|---|---|---|---|---|---|
| guard_01 | scenes/enemies/sandbox_guard.tscn | 100 | 15 | 500ms | Cận chiến tại chỗ, hồi phục 600ms |
| brute_01 | scenes/enemies/sandbox_brute.tscn | 140 | 25 | 850ms | Lao 180px/s trong active 180ms, hồi phục 1100ms |

Brute dùng scene kế thừa và EnemyConfig/AttackData riêng, silhouette đa giác lớn hơn, màu khác và nhãn BRUTE. Cả hai đều có thể bị parry, hurt và death ngắt đòn. Đây là hai biến thể cận chiến với cách ra đòn khác nhau, chưa có quái tầm xa.

AttackCoordinator là Node cục bộ của sandbox, không autoload. Chỉ một quái giữ lượt từ telegraph đến hết attack. Kết thúc/ngắt đòn trả lượt, có khoảng nghỉ chung 250ms trước telegraph kế tiếp. Quái còn lại vẫn có thể di chuyển. Khi rời encounter, brute bị tắt xử lý, ẩn và bỏ collision layer của hurtbox; guard trở lại chế độ thử một quái.

Telegraph có thanh tiến độ và mũi tên hướng đánh, kèm nhãn state. HUD báo PRESS J NOW TO CHAIN trong cửa sổ combo và NEXT HIT QUEUED sau khi đã nhận lệnh. Các timing combo giữ nguyên; chưa tinh chỉnh dựa trên phản hồi người chơi.

## Bằng chứng thực chạy

Executable: Godot_v4.7.2-stable_win64_console.exe. Chạy từ root với --path .; log nằm trong .godot thay vì user:// để tránh lỗi quyền ghi AppData.

| Check | Tham số | Kết quả |
|---|---|---|
| Import | --headless --editor --import --quit | Exit 0, không lỗi parser |
| Encounter | --headless --script res://tests/encounter_regression.gd | 23 PASS, 0 FAIL |
| Combo/parry/AI | --headless --script res://tests/combo_ai_regression.gd | 27 PASS, 0 FAIL |
| Combat | --headless --script res://tests/combat_regression.gd | 19 PASS, 0 FAIL |
| Movement | --headless --script res://tests/movement_regression.gd | 17 PASS, 0 FAIL |
| Smoke | --headless --script res://tests/sandbox_smoke.gd | PASS |
| Main scene | --headless --quit-after 120 | Exit 0 |
| Input-only playthrough | --headless --fixed-fps 60 --script res://tests/encounter_playthrough.gd | PASS, 704 tick, người chơi còn 5 HP; cả hai quái 0 HP |
| Render preview | --script res://tools/capture_sandbox.gd | Exit 0, PNG lưu thành công |
| Whitespace | git diff --check | Exit 0; có cảnh báo chuẩn hóa CRLF/LF |

Tổng regression: 86 kiểm tra PASS. Lượt input-only chỉ điều khiển move/attack/parry sau khi gọi start_encounter; không sửa HP, transform, AI state hoặc damage để thắng. Nó chứng minh đường thắng cho bot này, không đo độ khó hoặc tính công bằng đối với người chơi. Các bài regression riêng có dùng API/state để cô lập tình huống.

23 kiểm tra encounter bao phủ khởi tạo tùy chọn; config scene brute; checkpoint; không chồng lượt; cả hai archetype có lượt; damage qua hitbox; lunge và single-hit; parry brute; nhả lượt; pause timer; clear; retry; không sinh bản sao khi bắt đầu lại; thoát encounter; tắt hurtbox brute; khôi phục guard; cue combo.

## Kiểm tra hình ảnh

Đã render bằng OpenGL Compatibility trên Intel UHD Graphics 630 và xem ảnh 1280×720. Phát hiện HUD chồng dòng và nhãn quái đè nhau; đã tách Controls/Status/CombatCue và chuyển nhãn quái thành ba dòng. Ảnh sau sửa: [encounter.png](evidence/encounter.png).

Tool chụp đặt cảnh ở một frame telegraph có kiểm soát rồi pause để lưu ảnh; ảnh không phải bằng chứng chơi tay hoặc ảnh thắng. GPU render báo không ghi được shader cache và kho chứng chỉ Windows không đọc được; PNG vẫn lưu thành công. Import editor vẫn bị chặn lưu settings ngoài workspace. Không có lỗi script/runtime trong các test.

## Giới hạn và bước tiếp

Hai archetype và encounter logic đã có, nhưng M1/M2 vẫn chờ QA tương tác keyboard/controller, cảm giác camera, combo/parry và độ rõ telegraph. Chưa có âm báo telegraph, animation sản xuất, input remap hoặc profiling FPS. AI chỉ dùng nền phẳng tại sandbox, chưa pathfinding qua khe. Canon vẫn BLOCKED_CANON.

Bước tiếp theo: nghiệm thu người chơi và tinh chỉnh encounter theo phản hồi trước khi xây boss sandbox hai phase (M3). Chưa coi M2 là PASS toàn bộ chỉ dựa trên test tự động.
