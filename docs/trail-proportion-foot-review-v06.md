# Trail 01 — cân tỷ lệ và nhịp bàn chân v06

Lượt chỉnh tiếp: [v07 đầu/bàn tay và làm sạch vai](trail-head-hand-shoulder-v07.md). Nhịp bàn chân của v06 được giữ; v07 tăng nhẹ đầu/tay và thay riêng ảnh torso.

Phản hồi mới: dáng v05 tạm ổn, tỷ lệ đầu/chân và bàn chân còn chưa phù hợp. Đây là lượt chỉnh trong **Body pose review**, không phải nghiệm thu toàn bộ nhân vật hoặc animation.

## Thay đổi tỷ lệ

| Phần | v05 → v06 | Cách áp dụng |
| --- | --- | --- |
| Đầu | rộng 11,8 → 13,2, tăng khoảng 12% | Scale đều, giữ điểm nối cổ; tăng đầu nhẹ vì bản trước đọc nhỏ so với thân |
| Đùi | bề ngang giảm 21% | Giữ chiều dài và hai tâm khớp; chỉ hiệu chỉnh ngang theo trục riêng của mảnh ảnh |
| Cẳng chân | bề ngang giảm 18% | Cùng mức giảm ở các pose, giữ vị trí gối/cổ chân |
| Hông | rộng 15 → 13,8 | Thu silhouette áo/quần tại hông cho khớp chân gọn hơn |
| Bàn chân | dài 10 → 12,2, tăng 22% | Scale đều cả sandal, giải lại vị trí cổ chân theo đế ảnh |

Chỉ thay transform/UV và đăng ký khớp, không chỉnh sửa bitmap hoặc tạo ảnh nguồn mới. Head/torso/cloth vẫn giữ tỷ lệ ảnh. Hiệu chỉnh ngang chân là thay đổi có chủ đích theo phản hồi, không thay chiều dài hoặc dịch sai tâm khớp. Body offset được cân lại với kích thước sandal để pose đứng không kéo chân vượt tầm.

## Nhịp bàn chân

`scripts/player/trail_foot_articulation.gd` dùng mesh UV nhỏ chỉ cho từng sandal, có trục cổ chân và điểm gập ở phần trước bàn chân. Trong một vòng:

1. Tiếp đất bằng gót, mũi hơi nâng.
2. Đặt đế xuống trong pha chịu lực.
3. Nâng gót; phần trước bàn chân gập và tiếp tục tỳ mặt đất.
4. Rời đất, thu chân rồi chuẩn bị chạm gót ở vòng kế tiếp.

Gối được giải theo cổ chân **sau khi** tính góc/gập bàn chân; phần hình cẳng chân và sandal dùng cùng vị trí nối. Metadata có điểm gót/ức bàn chân/mũi và đường viền đế đọc từ alpha của ảnh nguồn. Grounding dựa trên đường đế cong thực tế, không dùng đáy khung chữ nhật. Một ảnh sandal được biến dạng liên tục theo pha; đây không phải tám sprite bàn chân mới được vẽ riêng.

Scene giờ hiển thị trạng thái bàn chân gần/xa đúng pha đang kéo. Viewer điều khiển phase và cập nhật pose trong cùng lượt xử lý để nhãn và khung hình không lệch một frame.

## Xem lại

Vào **P → Equipment attachment lab → Body pose review**. Chọn `stand`, `dao_ready`, `walk`; xem ở 0,25× và 1× hoặc kéo thanh phase. `Joints` hiển thị thêm ba điểm đế.

- [Pose và tỷ lệ v06](evidence/trail-layered-poses-v06.png) · [v05 để đối chiếu](evidence/trail-layered-poses-v05.png).
- [Tám pha toàn thân v06](evidence/trail-layered-walk-v06.png).
- [Cận chân theo từng pha, có mặt đất](evidence/trail-foot-detail-v06.png).
- [Scene đang chạy](evidence/trail-layered-review-stage-v06.png).

## Kiểm tra

Render OpenGL thật: **25 assertions PASS**, qua **132 pose** (stand/dao_ready và 64 pha walk mỗi hướng). Bao gồm alpha kết nối thân–đầu–chi, tầm chân, pixel đế không xuyên mặt đất quá sai số 2 pixel ở tỷ lệ 6×, gót chạm/mũi nâng, đế chịu lực, nâng gót khi đẩy, và nối vòng. [Log](evidence/trail-proportion-foot-visual-v06.log).

Navigation regression 4 PASS; smoke thực đã đi qua nút mở review, kéo phase, play/pause, đổi tốc độ, mirror và quay lại lab. Copilot preflight timeout nên review do phiên Codex hiện tại thực hiện. Không có SCRIPT ERROR trong lượt chạy cuối; cảnh báo chứng chỉ hệ thống vẫn còn trong môi trường.

## Còn chờ đánh giá bằng mắt

- [ ] Đầu so với cổ, vai và thân đã phù hợp.
- [ ] Đùi/cẳng chân gọn vừa, khớp không rời khi co chân.
- [ ] Sandal đủ lớn nhưng không lấn át cổ chân.
- [ ] Chạm gót, tỳ đế, nâng gót, thu chân đọc được và không tạo cảm giác trượt/giật khi xem vòng lặp.

Đây vẫn là walk tại chỗ để rà hình, chưa kiểm tra chân trụ trong tọa độ thế giới khi chạy ngoài map. Nếp vải và ngón chân chưa có corrective artwork riêng. Không mở rộng animation/vũ khí/VFX hoặc xuất Windows trong lượt này; chất lượng v06 vẫn chờ người dùng xem lại.
