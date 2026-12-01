# Quy chuẩn địa hình và màn traversal

## Đơn vị và khả năng đọc

Godot 2D, +X sang phải, +Y xuống dưới; 1 unit = 1 logical pixel. Tile tham chiếu 32px, viewport 1920×1080. Mặt trên của Rect2 là điểm chân đứng; sprite/grass trang trí không làm thay collider.

Mặt đá đứng bám được có dây leo và các vạch ngang dễ nhận ra, không chỉ phân biệt bằng màu. Cỏ/moss ở mặt trên chỉ biểu thị bề mặt đứng được, không tự cấp quyền bám. Background đồi/rừng không có collision; không vẽ chúng sáng/đậm như mặt chơi để tránh hiểu nhầm.

## Authoring một bề mặt

1. Dùng StaticBody2D với collision layer world (1), collider đúng hình silhouette chơi.
2. Chỉ thêm group `climbable` cho vật liệu được thiết kế cho bám/leo. Tường nhẵn, boundary và trần không có quyền bám mặc định.
3. Bề mặt phải có side face gần đứng và top face gần ngang để bắt mép. Không coi collider cong/dốc tùy ý là mép đã hỗ trợ.
4. Để ít nhất 80px headroom ở chỗ đứng sau mantle cho body cao 64px và biên an toàn. Kiểm tra cả hành trình kéo người, không chỉ điểm kết thúc.
5. Cho điểm đáp đủ rộng, khởi đầu nên từ 96–128px; chừa khoảng nghỉ trên đỉnh trước encounter hoặc cú nhảy tiếp theo.
6. Nếu tầng trên khó, đặt sàn đỡ hoặc checkpoint bên dưới; không buộc đoán điểm đáp ngoài khung hình.

Grip/mantle hiện chỉ neo vào static terrain. `AnimatableBody2D` bị loại khỏi grip ngay cả khi có group; moving platform vẫn hỗ trợ đứng/được chở như trước. Không quảng bá bám/leo moving platform đến khi có local anchor, vận tốc nền, xử lý phá hủy và test tương ứng.

Motor dùng ray ở vùng thân/tay để xác minh side/top, thử collider ở chỗ treo/chỗ đứng và dùng `move_and_collide` trong mantle. Vật cản mới xuất hiện sẽ ngắt mantle thay vì teleport xuyên trần. Không dùng Tween dịch chuyển gameplay qua tường.

## Tuyến Grove hiện có

Layout tại `data/levels/traversal_grove.tres`, kiểu `TraversalLayout`; scene dùng lại `movement_sandbox.tscn`. T mở checkpoint đầu nhánh, E về khu cũ, R về checkpoint mới nhất. Toàn map có bound phải 6800px, nhánh mới bắt đầu tại x=3200.

| Đoạn | Hình học chính | Mục đích |
|---|---|---|
| Entry | Spawn (3450, 900), sân tới x=3820 | Đọc điều khiển và lấy đà |
| First cliff | Rect(3900, 740, 140, 400) | Thử nhảy đôi hoặc bắt mép |
| Grove rest | Rect(4220, 650, 220, 490), checkpoint (4320, 650) | Khoảng nghỉ, đổi chiến thuật |
| Tall wall | Rect(4640, 420, 180, 720) | Bám/leo/bám mép, headroom rõ |
| Canopy rest | Rect(5000, 580, 220, 560), checkpoint (5100, 580) | Đáp tầng trên, retry an toàn |
| Optional perch | Rect(5520, 700, 140, 440) | Bệ tùy chọn cho nhảy/đổi cao độ |
| Exit | Rect(5880, 860, 920, 400), vùng hoàn tất từ x=6380 | Kết thúc lab traversal |
| Recovery floor | Rect(3820, 1140, 2060, 120) | Đỡ cú rơi và cho leo trở lại |

Sàn hồi phục không phải hành lang xuyên qua mọi cột: các vách vẫn có collision tới đáy, người chơi cần leo hoặc trở lên tuyến trên. Bệ tùy chọn không bắt buộc cho mọi đường hoàn tất. Đây là lab khả năng di chuyển; chưa phải màn sản xuất 10–15 phút hay chương canon.

Checkpoint tự kích hoạt khi người chơi sống, đứng trên bề mặt đúng cao độ và trong vùng ngang quanh cờ. Điểm respawn cố định ở giữa mặt đá, không lưu vào file tiến trình. Checkpoint dùng ID `grove_rest`/`canopy_rest`; entry là `grove_entry`. Khi đổi layout phải giữ ID ổn định hoặc có migration nếu sau này đưa vào save.

## Pipeline thiết kế màn tiếp theo

1. Lập graph entry → tutorial cơ chế → thử kết hợp → khoảng nghỉ → encounter → checkpoint → climax → exit; story node chỉ thêm khi có canon đã duyệt.
2. Gán `required_abilities` cho từng kết nối: single jump, double jump, grip, climb, mantle, dash. Có nhánh thay thế nếu kỹ năng chưa mở.
3. Blockout bằng collider trước, đo từ [profile nhân vật](character-traversal.md). Ghi cả gap ngang, chênh cao, chiều rộng đáp và headroom.
4. Dùng bot/input test hoặc chơi thật để chứng minh từng kết nối; tách test vị trí cô lập với playthrough không dịch chuyển.
5. Đặt checkpoint trên nền tĩnh và thử retry từ mọi trạng thái. Không đặt cờ cạnh mép, dưới hazard hoặc trong hitbox quái.
6. Thêm art theo lớp xa → trung → mặt chơi → foreground; giữ mép chơi rõ sau khi trang trí.
7. Thử camera, mật độ VFX, reduced flash/shake và các độ phân giải; sau đó mới nghiệm thu độ khó/nhịp màn.

Prototype lưu Rect2 trong Resource để tuning nhanh. Level sản xuất nên dùng authored scene/TileMapLayer, manifest level/checkpoint/encounter ổn định; không coi index của mảng platform là ID save. Không nâng engine hoặc thêm plugin chỉ để thay blockout.

## Art và kiểm tra map

- Nền hiện có gradient, ba dãy địa hình xa và rừng parallax theo camera; mặt chơi có top cap, cỏ, đường nứt/strata và dấu bám.
- Trang trí gốc bằng code/vector, không sao chép IP tham chiếu; các hình cây/đá chỉ là môi trường prototype, không xác nhận bối cảnh văn hóa.
- Foreground không che tay bám, chân, hazard hoặc telegraph. Không vẽ cạnh đứng “bám được” lên collider chưa tag.
- Không đặt các giá trị cực đại đo được liền nhau thành chuỗi bắt buộc. Các vách cao của lab có sàn hồi phục và khả năng leo, không là yêu cầu nhảy chay.
- Chạy lại regression sau đổi geometry. FPS vẫn là mục tiêu; nền nhiều lớp chưa có profiling xác nhận đạt 60 FPS.
