# Tutorial liền mạch — báo cáo QA

Ngày: 2026-12-01. Windows, Godot 4.7.2, physics 60 Hz. Main scene: `scenes/levels/tutorial/guided_tutorial.tscn`.

## Cách mở

F5 bắt đầu bảy bài: move, combo, double jump, parry, encounter hai quái, traversal Grove và boss tutorial. HUD chỉ rõ mục tiêu/checkpoint; chỉ gate bài hiện tại đóng.

R retry checkpoint, giữ bài đã xong. E bắt đầu boss khi tới bài cuối. N reset toàn course; L vào laboratory. T/F/B/E fast travel của laboratory không bỏ qua được bài trong tutorial. Tại laboratory, N mở tutorial mới; T/F/B tiếp tục dùng để thử riêng.

Course chỉ giữ tiến trình trong lượt hiện tại; N, L hoặc đóng game không giữ course cũ. Settings vẫn lưu preference riêng.

## Kiểm thử thực chạy

Godot console: `--headless --fixed-fps 60 --quit-after 20000 --path . --script res://tests/<name>.gd --log-file .godot/course-final-<name>.log`.

| Script | Kết quả |
|---|---|
| tutorial_regression | 36 PASS, 0 FAIL |
| tutorial_navigation | 8 PASS, 0 FAIL |
| advanced_traversal_regression | 37 PASS, 0 FAIL |
| traversal_regression | 5 PASS, 0 FAIL |
| movement_regression | 17 PASS, 0 FAIL |
| combo_ai_regression | 27 PASS, 0 FAIL |
| encounter_regression | 23 PASS, 0 FAIL |
| combat_regression | 19 PASS, 0 FAIL |
| boss_regression | 22 PASS, 0 FAIL |
| boss_navigation | 8 PASS, 0 FAIL |
| presentation_regression | 29 PASS, 0 FAIL |
| sandbox_smoke | PASS |
| tutorial_playthrough | PASS, 3291 tick, đủ 7 bài, 0 death, kết thúc 100 HP |
| grove_playthrough | PASS, 784 tick |
| boss_playthrough | PASS, 777 tick, HP tối thiểu 100 |
| encounter_playthrough | PASS, 704 tick, kết thúc 5 HP |

Tổng **231 regression PASS**, cộng smoke và bốn input-only playthrough; mọi script exit 0, không script/runtime error hoặc cảnh báo rò object trong lượt cuối.

Tutorial playthrough bắt đầu từ spawn, chỉ điều khiển input move/jump/grab/climb/attack/parry và event E. Không sửa transform, HP, jump budget, actor state hoặc lesson proof để thắng. Hồi máu/checkpoint là cơ chế thật. HP cuối không chứng minh toàn course không nhận damage; no-damage boss standalone có test riêng.

3291 tick khoảng 54.9 giây mô phỏng cho bot đã biết cơ chế, không là thời gian người chơi lần đầu hoặc benchmark hiệu năng. Chưa nghiệm thu mục tiêu vertical slice 10–15 phút.

36 scenario checks bao phủ rule/proof/position, chết/pause, snapshot và retry, completion idempotent, gate/actor activation, chặn lab shortcut, combo thật, shield partner, parry mở encounter, coordination, mantle hoàn tất, checkpoint không heal liên tục, E bắt đầu boss, boss phase/retry và completion focus. Scenario test có fixture state/proof/HP để cô lập nhánh, tách khỏi full input-only test.

8 navigation checks gồm F5 main, course tải được, N reset, settings chặn exit khi pause, L vào lab, lab còn traversal, N trở lại course mới và chuyển scene không kẹt pause.

## Render

Đã render OpenGL Compatibility trên Intel UHD Graphics 630, chụp và xem 1280×720:

- [Mở đầu](evidence/tutorial-entry.png)
- [Bài parry](evidence/tutorial-parry.png)
- [Nghỉ trước boss](evidence/tutorial-boss-rest.png)
- [Hoàn thành](evidence/tutorial-complete.png)

Đã bỏ nhãn debug/gate tương lai khỏi course, dedup checkpoint cùng vị trí, chỉ hiện marker liên quan. Nền HUD tránh đường gate/nền cắt chữ; checkpoint dùng tên dễ hiểu thay vì ID nội bộ.

`tools/capture_tutorial.gd` có đặt state/proof/HP có kiểm soát để dựng ảnh UI. Ảnh hoàn thành không là bằng chứng thắng bằng input; bằng chứng đó nằm trong playthrough riêng.

## Phạm vi

Không thêm canon, reward, chapter unlock, persistent save hoặc boss màn chính. Art quái/boss vẫn placeholder. M4 IN_PROGRESS; chưa hoàn thành M5, profiling, export hoặc controller QA. Nghiệm thu cảm giác chơi/độ khó tiếp tục DEFERRED.

Cảnh báo cũ còn: kho chứng chỉ Windows không đọc được, editor không ghi được settings ngoài workspace. Lượt cuối `--editor --import --quit` exit 0, không parser error; main scene mặc định chạy `--quit-after 120` exit 0, không script/runtime error. `git diff --check` exit 0, chỉ có cảnh báo CRLF/LF. Các liên kết README và tài liệu tutorial đã kiểm tra tồn tại.

Xem [thiết kế tuyến](design/guided-tutorial.md) và [checklist nghiệm thu sau](playtest-acceptance-checklist.md).


Latest recovery behavior and verification: [recovery QA](recovery-qa.md). Session snapshots survive scene changes; disk progress saving is not implemented.
