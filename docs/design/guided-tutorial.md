# Tutorial liên tục — thiết kế và authoring

Tuyến học cơ chế phi canon, dùng lại Grove, nhân vật và boss tutorial hiện tại. Không đại diện một chương chính thức hoặc độ khó boss màn chính.

## Trình tự

| Stable ID | Điều kiện hoàn thành | Checkpoint / thiết kế an toàn |
|---|---|---|
| move | Đi tới marker, đứng trên nền ở x≥260 | Trailhead; không có đối thủ hoạt động |
| combo | Đòn combo thứ ba thực sự trúng dummy | Practice clearing; không chỉ đếm số lần bấm J |
| double_jump | Có event air_jump rồi đứng ở x≥800 | Platform trail; gate chặn bỏ qua bài |
| parry | Parry thật với nguồn là đối tác tập luyện | Training court; đối tác có shield nên không chết trước khi parry |
| encounter | Guard và Brute đều bị hạ | Training court; dùng AttackCoordinator chung |
| traversal | Có mantle_completed và tới exit Grove | Grove entrance, Grove ledge, Canopy ledge; sàn hồi phục |
| boss | E bắt đầu trận, hạ boss khi người chơi còn sống | Boss rest tại (6000, 860), nghỉ trước khi bắt đầu |

Chỉ gate của bài hiện tại đóng; các gate còn lại mở và không collision. Gate không có group climbable, visual khớp vùng cản; không khóa X bằng tường vô hình. Các nhãn debug và phím fast travel của lab không dùng để bỏ qua bài trong tutorial.

Đối tác parry có shield ở bài 4 để tránh softlock nếu bị hạ trước khi ghi nhận parry. Hoàn tất bài mới bỏ shield và bật Brute. Không tăng damage/HP hoặc rút ngắn telegraph để kéo dài tutorial. Boss chờ E, không tự đánh lúc người chơi vừa đáp xuống sau traversal.

## Checkpoint và retry

- R giữ các bài đã hoàn thành, reset đối thủ/boss liên quan và input cũ.
- Checkpoint kích hoạt khi người chơi đi tới bề mặt/vùng nghỉ hợp lệ; không teleport để mở bài. Boss rest được chốt sau khi người chơi tới sân boss.
- Checkpoint snapshot bằng chứng của bài hiện tại. Đã mantle rồi tới Canopy ledge thì retry không bắt quay về vách trước chứng minh lại.
- Đổi bài xóa proof bài cũ; event trước bài không tự hoàn thành bài sau.
- Mỗi checkpoint/bài hồi máu lần kích hoạt đầu; đứng yên trên cờ không hồi liên tục. Respawn khôi phục sức khỏe như trước.
- Boss đã bắt đầu thì retry reset trận và tiếp tục từ checkpoint, không bắt nhấn E lại.
- N reset toàn tuyến; N ở lab mở tutorial mới. L vào laboratory và giữ snapshot course trong phiên chơi. Menu thất bại cho phép trở lại bài/khu/scene đã mở. Đóng game xóa tiến trình phiên vì chưa có save ra đĩa. Xem [recovery QA](../recovery-qa.md).
- Preference âm lượng/accessibility vẫn lưu riêng bằng GameSettings; chưa có persistent save/resume tiến trình.

Thắng boss mở Tutorial Complete, khóa điều khiển gameplay và focus nút Replay. Có nút replay/laboratory dùng chuột hoặc bàn phím. Không cấp reward/chapter unlock/story flag chưa thiết kế.

## Data và ownership

| Thành phần | Trách nhiệm |
|---|---|
| TutorialLesson | Stable ID, title/hint, required_events, reach_x, condition_key, checkpoint title/position, gate position |
| TutorialFlow | Thứ tự bài và tên checkpoint bổ sung |
| TutorialProgress | Completed IDs, proof hiện tại, snapshot checkpoint, completion idempotent |
| guided_tutorial.gd | Nối event thật, bật/tắt actor, kiểm tra vị trí, checkpoint, HUD và input |
| lesson_gate.gd | Collision/visual gate; không quyết định hoàn thành bài |
| guided_tutorial.tscn | Kế thừa sandbox, thay orchestration và gắn flow Resource |

`data/tutorial/grove_tutorial.tres` trỏ tới `01_move.tres` → `07_boss.tres`; Resource không bị sửa khi chơi. Boss config được duplicate để đặt arena world bounds 5920–6740; boss sandbox riêng giữ nguyên profile.

`record_event(kind)` chỉ ghi khi chưa hoàn tất và không pause. `evaluate(context)` yêu cầu người chơi sống, đủ proof và đúng condition/vị trí; mỗi call tiến tối đa một bài. `capture_checkpoint(id)`/`retry_current()` lưu và phục hồi proof theo lesson index. `lesson_changed`/`tutorial_completed` là event orchestration, không gây damage.

`mantle_completed` mới được emit khi physics mantle kết thúc. `mantle` vẫn là event bắt đầu cho animation/VFX; mantle bị ngắt không được tính là hoàn tất.

## Quy trình sửa hoặc thêm bài

1. Chọn stable ID, sửa hint/rule trong Resource.
2. Dùng event gameplay hoặc condition/vị trí kiểm chứng được; không hoàn thành từ animation hay số lần bấm phím.
3. Thử geometry bằng profile kỹ năng thật; đặt gate sau vùng hoàn thành và chừa đường hồi phục.
4. Kiểm tra checkpoint không buộc chứng minh lại cơ chế chỉ có phía trước đoạn đã qua.
5. Nối producer/test nếu thêm event hoặc condition_key; đây chưa là editor graph tổng quát tự sinh mọi kiểu bài từ Resource.
6. Chạy scenario, navigation, input-only toàn course và regression trước đổi main scene.
7. Xem HUD với viewport mục tiêu; không dồn stable ID, nhãn trạm debug và nhiều gate tương lai lên màn học.

| Task | Owner skill | Depends | Acceptance |
|---|---|---|---|
| TUT01 | gameplay-design, game-director | Movement/combat/traversal hiện có | Bảy mục tiêu có rule và đường retry |
| TUT02 | godot-architecture | TUT01 | Resource, progress local, lab độc lập |
| TUT03 | ui-ux-accessibility | TUT02 | HUD, tên checkpoint dễ hiểu, completion focus |
| TUT04 | qa-testing | TUT02–03 | Scenario/navigation/input-only/regression |

Bằng chứng: [tutorial-qa.md](../tutorial-qa.md). Cảm giác chơi/độ khó vẫn [DEFERRED](../playtest-acceptance-checklist.md).
