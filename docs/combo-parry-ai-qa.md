# M2 — Combo, parry và quái cận chiến sandbox

Ngày kiểm tra: 2026-12-01. Godot 4.7.2, Windows, physics 60 Hz.

## Chơi thử

Mở project.godot, nhấn F5. E chuyển giữa điểm bắt đầu movement và đấu trường bên phải. J đánh; nhấn J tiếp trong đoạn hồi phục để nối combo. K parry. R reset người chơi, mục tiêu và quái. Esc pause.

- Combo ba đòn gây 25/30/40 damage. Cửa sổ nhận lệnh nối nằm ở 200–320ms từ lúc bắt đầu từng đòn, khai báo trong Resource. Lệnh quá sớm bị từ chối; giữ J không tự nối. Đòn tiếp theo bắt đầu sau khi đòn trước hoàn tất recovery, không cắt ngắn active/recovery. Chuỗi kết thúc ở đòn ba hoặc khi không có lệnh nối. Đây là window nhận input combo, chưa phải cơ chế cancel tổng quát.
- Parry trước mặt có cửa sổ 120ms, cooldown 500ms. Đòn phía sau hoặc ngoài cửa sổ vẫn gây damage. Parry thành công khiến quái choáng 650ms. Màu xanh trên nhân vật báo cửa sổ parry; giữ K không tự parry.
- Người chơi có 100 HP; hit quái gây 15 damage, i-frame 450ms, hurt 200ms. Hurt/death ngắt hành động; chết chờ R. Dash không có bất tử. HUD hiển thị HP, state và số đòn.
- Quái sandbox có 100 HP: tuần tra, truy đuổi, báo đòn 500ms, tấn công, hồi phục, choáng, quay về và chết. Telegraph màu vàng kèm nhãn trạng thái. Có kiểm tra tầm nhận diện, khung nhìn và tường; leash 430px từ điểm xuất phát. Quái chết không gây hit muộn.
- Hitbox hai phe dùng collision mask riêng, có kiểm tra tường giữa nguồn và hurtbox. Pause/respawn xóa cả combo đang xếp hàng và parry đang mở.

## File và contract

- scripts/components/melee_combat.gd: combo queue, sequence, active hitbox hai phe, ray kiểm tra tường.
- scripts/components/health_component.gd: parry có hướng và signal parried(event), dedup theo source sequence.
- scripts/player/player_controller.gd và scenes/player/player.tscn: Health/Hurtbox, ATTACK/PARRY/HURT/DEAD, input J/K.
- scripts/enemies/sandbox_guard.gd và scenes/enemies/sandbox_guard.tscn: AI FSM và reset.
- scripts/resources/enemy_config.gd, data/enemies/sandbox_guard.tres: tuning AI.
- data/attacks/combo_1.tres đến combo_3.tres và enemy_melee.tres: tuning đòn đánh.
- scripts/resources/movement_config.gd: tuning parry/hurt.
- scripts/levels/movement_sandbox.gd: đấu trường, HUD, E/R.

## Kiểm thử thực chạy

Chạy Godot console với `--headless --path .` và các tham số bên dưới:

| Lệnh | Kết quả |
|---|---|
| --editor --import --quit | Exit 0, không lỗi parser |
| --script res://tests/combo_ai_regression.gd | 27 PASS, 0 FAIL, exit 0 |
| --script res://tests/combat_regression.gd | 19 PASS, 0 FAIL, exit 0 |
| --script res://tests/movement_regression.gd | 17 PASS, 0 FAIL, exit 0 |
| --script res://tests/sandbox_smoke.gd | PASS, exit 0 |
| --quit-after 120 | Main scene exit 0 |

27 kiểm tra mới bao gồm cửa sổ combo, ba đòn và damage; parry trước/sau/hết hạn/cooldown; telegraph không damage; hit quái; parry làm choáng; ngắt đòn khi hurt/death; leash; retry; người chơi chết/respawn; pause quái; xóa combo khi pause; tường chặn nhận diện; reset R; chuyển khu bằng E.

Các kiểm tra logic combo/parry có gọi API trực tiếp để xác minh state và timing, kết hợp kiểm tra input K, hitbox thực và FSM. Chưa có playthrough tương tác hoặc benchmark. Cảnh báo môi trường cũ vẫn còn: không ghi được user://logs/editor settings và không đọc được kho chứng chỉ Windows; không xuất hiện lỗi script/runtime trong các run.

## Phạm vi còn lại

Đây là một loại quái cận chiến placeholder; chưa hoàn thành mục tiêu hai loại quái của M2. AI chỉ được bố trí trên nền phẳng của đấu trường, chưa có pathfinding qua khe hoặc platform. Chưa có âm báo telegraph, animation sản xuất, hitstop, knockback, stamina, multi-hit hoặc cancel window tổng quát. Chưa nghiệm thu tay độ rõ telegraph, độ dễ nối combo và độ khó parry. M1/M2 vẫn IN_PROGRESS; canon tám chương vẫn BLOCKED_CANON.

Bước kế tiếp: nghiệm thu vòng đấu thực tế, tinh chỉnh input/telegraph theo phản hồi, rồi thêm enemy archetype thứ hai và kiểm thử encounter trước boss sandbox.
