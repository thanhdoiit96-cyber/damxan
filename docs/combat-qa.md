# M2 — Combat một đòn và mục tiêu tập luyện

Ngày: 2026-12-01. Windows, Godot 4.7.2, physics 60 Hz.

## Cách thử

Mở project.godot và nhấn F5. Mục tiêu nằm bên phải điểm xuất phát, tại x=320. Tiến sát mục tiêu, quay mặt về nó và nhấn J. Mỗi đòn gây 25 damage; mục tiêu có 100 HP. Phím R khôi phục mục tiêu và đưa người chơi về điểm xuất phát. Esc tạm dừng, hủy đòn hiện tại và yêu cầu nhả phím trước khi nhận input mới.

Vùng đánh màu vàng chỉ xuất hiện trong pha active; vùng xanh nhạt thể hiện startup/recovery. Mục tiêu có thanh máu, nhãn số máu, đổi màu khi trúng đòn và tối màu khi bị hạ. Đây là hình học placeholder, không phải nhân vật canon.

## Kiến trúc và quy tắc

- AttackData Resource: data/attacks/sandbox_light.tres, thời gian 90/80/180ms, tuning damage/kích thước/tầm đánh.
- MeleeCombat: Area2D hitbox layer 4/mask 7; physics quyết định active window và damage. Mỗi nguồn có sequence tăng dần; mỗi lần đánh chỉ nhận một hit cho một HealthComponent.
- Hurtbox: Area2D layer 7, tham chiếu HealthComponent. Mục tiêu không có body cản người chơi.
- HealthComponent: xác minh target ID, damage hữu hạn và dương, dedup theo sequence của nguồn, i-frame tùy cấu hình; emit damaged(event), died().
- Controller sở hữu input/state ATTACK. Không nhận đòn mới, dash hoặc jump trong startup/active/recovery. Giữ hướng vung đòn; vận tốc ngang giảm dần trong đòn, gravity vẫn chạy.
- Pause/respawn hủy đòn; reset mục tiêu không tái tạo combat sequence. Feedback chỉ nghe damage, không tự quyết định hit.

Knockback, cancel_windows, multi_hit_interval_s và stamina_cost mới là trường dự phòng trong Resource, chưa thực thi. Chỉ hỗ trợ single-hit, không stamina, không cancel window. Chưa có parry, combo, hitstop, âm thanh hoặc AI. Hitbox chưa kiểm tra đường nhìn qua tường; chỉ sử dụng vùng tập luyện thoáng hiện tại. Quy tắc sequence giả định sự kiện đồng bộ, không phải giao thức multiplayer.

## Kết quả thực chạy

Executable: Godot_v4.7.2-stable_win64_console.exe. Chạy từ root với --headless --path . và:

| Tham số | Kết quả |
|---|---|
| --editor --import --quit | Exit 0, không lỗi parser |
| --script res://tests/combat_regression.gd | 19 PASS, 0 FAIL, exit 0 |
| --script res://tests/movement_regression.gd | 17 PASS, 0 FAIL, exit 0 |
| --script res://tests/sandbox_smoke.gd | PASS, exit 0 |
| --quit-after 120 | Main scene chạy thành công, exit 0 |

Combat regression bao phủ: startup không damage; từ chối đánh chồng; một hit khi overlap nhiều tick; không cancel recovery; dash không ngắt recovery; đòn kế tiếp trúng lại; quay sai hướng bị hụt; hạ mục tiêu; mục tiêu chết không nhận damage; reset; pause hủy startup; giữ J sau resume không tự đánh; input mới đánh được; respawn không để hit muộn; receiver dedup; event mới; i-frame và hết hạn; camera snap khi respawn.

Môi trường tiếp tục báo lỗi ghi user://logs, kho chứng chỉ Windows và lưu editor settings bên ngoài workspace. Các lượt kiểm thử gameplay không có lỗi script/runtime.

Chưa nghiệm thu hình ảnh/cảm giác điều khiển bằng cửa sổ tương tác; headless chỉ xác minh logic. M1 vẫn chờ nghiệm thu trực tiếp; M2 IN_PROGRESS, mới hoàn thành lát combat một đòn + dummy. Hai enemy, combo/parry và QA tương ứng là các bước tiếp theo. Canon vẫn BLOCKED_CANON.
