# Trail 01 — đầu, bàn tay và vai v07

Theo phản hồi mới: tăng đầu/bàn tay một chút và bỏ hình vai/cánh tay cũ còn trên lớp thân áo. Phạm vi vẫn là **Body pose review**, chất lượng v07 chờ xem lại.

## Đã sửa

- Đầu rộng 13,2 → 13,9, tăng khoảng **5,3%** so với v06, scale đều quanh điểm nối cổ.
- Hai bàn tay tăng **10%**. Cổ tay/điểm nắm được giải lại theo kích thước mới; điểm nắm đao vẫn gắn với tay.
- Tách mảnh thân áo đã làm sạch: bỏ họa tiết vai và đường nét cánh tay cũ trên lớp torso. Họa tiết vai được giữ trên lớp upper arm, không còn vẽ kép trên thân.
- Đưa tâm vai gần từ `(3, -63)` về `(1.4, -64.7)`, vai xa từ `(-2, -63)` về `(-1.2, -64.7)` theo tọa độ nhân vật. Căn lại vị trí tay nghỉ và tay cầm đao để khuỷu/cổ tay không bị kéo quá tầm.

Độ dày chân và nhịp sandal của v06 được giữ trong lượt chỉnh này.

## Xem trực tiếp và ảnh

**P → Equipment attachment lab → Body pose review**. Dùng stand/dao_ready/walk, xem hai hướng trên nền sáng/tối; có 0,25×, pause/scrub và Joints.

- [Cận đầu–vai–bàn tay](evidence/trail-upper-detail-v07.png).
- [Pose toàn thân](evidence/trail-layered-poses-v07.png).
- [Tám pha walk](evidence/trail-layered-walk-v07.png).
- [Scene rà hình](evidence/trail-layered-review-stage-v07.png).

## Ảnh nguồn và cách dùng

Dùng **built-in imagegen** để sửa/tách riêng torso từ `assets/sprites/trail_01/body-layered-v02.png`. Kết quả lưu nguyên RGBA tại `assets/sprites/trail_01/torso-clean-v01.png`, không sửa bitmap bằng Python. Các phần còn lại vẫn dùng atlas cũ.

[Prompt đầy đủ](art-direction/trail-01/torso-clean-v01-prompt.txt). Metadata vùng alpha, SHA-256, nguồn tham chiếu và trạng thái chưa duyệt tại `data/player/trail_01/torso-clean-registration-v01.json`. Python/Pillow chỉ đọc alpha để ghi vùng UV và hash. `layers_v02/torso.tres` và pose study đã chuyển sang mảnh torso mới. Ảnh atlas gốc vẫn giữ để đối chiếu.

## Kiểm tra

Render OpenGL: **31 assertions PASS**, kiểm tra **132 pose** ở hai hướng. Ngoài liền alpha/tầm chân/đế/loop của v06, thêm tầm với vai–cổ tay qua stand, dao_ready và 64 pha walk mỗi hướng. [Log](evidence/trail-head-hand-shoulder-v07.log).

Navigation 4 PASS, smoke nút vào/ra review và playback/scrub/mirror PASS. Copilot preflight timeout; review do phiên Codex hiện tại thực hiện. Không có SCRIPT ERROR trong lượt chạy cuối; môi trường vẫn có cảnh báo chứng chỉ và chặn ghi editor settings ngoài workspace khi import. Import ảnh nguồn đã hoàn tất trong project.

Các test này không nghiệm thu vẻ tự nhiên hoặc chất lượng mỹ thuật. Cần xem lại tỷ lệ đầu/bàn tay, vị trí vai và seam quanh nách/khuỷu/cổ tay. Đây vẫn là pose/walk study, không phải animation gameplay đã tích hợp hoặc thiết kế vũ khí cuối. Không xuất Windows.
