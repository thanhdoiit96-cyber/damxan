# Trail 01 — rà soát khớp và chuyển động v03

**BỊ NGƯỜI DÙNG TỪ CHỐI VỀ HÌNH ẢNH.** Ảnh `Screenshot 2026-12-01 163448.png` cho thấy hông–đùi bị rời, chân khuỵu và tư thế cứng. Các test bên dưới chỉ xác nhận toán học/trạng thái; không chứng minh ảnh thực tế liền khớp hoặc tư thế tự nhiên. Không dùng kết quả PASS này làm nghiệm thu chất lượng body.

Đã dừng mở rộng tính năng để sửa body trong Equipment attachment lab. Trạng thái cất/rút khi leo đã được duyệt; chất lượng body/animation và toàn bộ demo vẫn chờ người dùng xem lại.

## Nguyên nhân và bản sửa

- Trước đây mảnh tay/chân được kéo theo khung ảnh, không đăng ký đúng tâm khớp trong phần ảnh có alpha. Nay mỗi mảnh có hai pivot nguồn, ánh xạ chính xác vào vai–khuỷu, khuỷu–cổ tay, hông–gối và gối–cổ chân. Tay dùng riêng pivot cổ tay và điểm nắm; bàn chân đặt tại pivot cổ chân.
- Chiều dài mỗi đoạn chân là 16,5, hông ở độ cao 38; chân được kéo dài trong cùng chiều cao silhouette khoảng 65. Không phóng to collider hoặc actor. Vạt áo và đai eo vẫn là các vùng riêng.
- Pha trụ giữ chân trong tọa độ thế giới. Pha bước bắt đầu từ vị trí chân hiện tại, dùng easing và quỹ đạo nâng chân liên tục. Dừng có bước thu chân thay vì đặt chân về idle ngay. Nhún thân dùng cosine và blend theo tốc độ; gait blend theo quãng đường đi thật.
- Gối giữ cùng nhánh IK theo chiều nhân vật, tránh bẻ ngược sau đổi hướng. Xương được tính ở physics tick rồi dùng chung cho cả ảnh và guides.
- Tay cầm đao thấp và gần thân hơn để khuỷu có độ gập. Vũ khí tới điểm cất trong 65% đầu chuyển tiếp; phần còn lại dành cho tay rời vũ khí/chuẩn bị bám. Đường rút đi ngược lại. Điểm cất đao được nâng lên sau khi test phát hiện cổ tay vượt tầm tay. FSM và điều kiện cho phép leo giữ nguyên.

## Bằng chứng xem trực tiếp

[24 mẫu đang cầm đao](evidence/trail-body-cycle-v03.png) · [24 mẫu đã cất đao](evidence/trail-body-cycle-secured-v03.png)

Mỗi hàng là tám mẫu liên tiếp trong một chu kỳ di chuyển thật ở 60 Hz: slow walk, walk, run. Capture dùng cùng rig và ảnh nguồn; chỉ tăng tỷ lệ hiển thị để rà khớp. Không phải sprite sheet sản xuất hoặc clip animation đã vẽ hoàn chỉnh. Tái tạo bằng `tools/capture_trail_cycle.gd`, thêm `-- --secured` để chụp tay tự do.

Mở **P → Equipment attachment lab → View: near**, chọn ba tốc độ, thử khởi hành/dừng, trái/phải, năm profile vũ khí, cất/rút và leo qua mép. Bật Body guides để đối chiếu tâm khớp. Cần xem chuyển động trực tiếp ngoài bảng ảnh tĩnh.

## Kiểm tra kỹ thuật

Rig: 40 assertions; equipment transition: 43; advanced traversal: 37; movement: 17; navigation: 4. Tổng **141 assertions PASS**. Test rig bao gồm ánh xạ cả hai đầu mỗi mảnh ảnh, cổ tay/điểm nắm qua cất–rút của năm profile, giới hạn tầm tay, pha trụ, toàn chu kỳ và thu chân khi dừng, nhánh gối sau đổi hướng, pause/reset và hang/mantle thật.

Sai số ánh xạ pivot nhỏ hơn 0,001 đơn vị. Trong mẫu ở 60 Hz, bước thay đổi lớn nhất của cổ chân/gối theo tọa độ nhân vật lần lượt khoảng 4,78/4,05 (đi chậm), 8,39/7,42 (đi bộ), 9,76/9,39 (chạy). Đây là giới hạn kiểm tra giật vị trí, không thay thế đánh giá độ mượt bằng mắt. Test cũng kiểm tra chân trụ không trượt quá 0,05 đơn vị và mỗi đoạn chân giữ chiều dài đã định.

Copilot preflight bị timeout, phiên Codex hiện tại rà soát và sửa lỗi tầm tay cất đao, nhánh gối khi đổi hướng. Không có review Copilot được xác nhận. Runtime kiểm tra không có SCRIPT ERROR; môi trường vẫn báo root certificate store và quyền ghi log mặc định khi capture. Runner test ghi log vào workspace.

## Phạm vi còn cần duyệt

- [ ] Silhouette và tỷ lệ chân/thân nhìn tự nhiên ở View: near và wide.
- [ ] Vai, khuỷu, cổ tay, hông, gối, cổ chân không hở hoặc gập ngược qua toàn chu kỳ ba tốc độ.
- [ ] Khởi hành, dừng và đổi hướng không tạo bước giật dễ thấy; chân trụ không trượt.
- [ ] Năm profile giữ đúng điểm nắm; cất/rút và chuyển sang bám/leo không kéo dài tay hoặc làm tay xuyên thân.
- [ ] Hang/mantle trên địa hình thật giữ điểm bám và silhouette đọc được.

Các mục này là nghiệm thu hình ảnh còn mở, không tự đánh dấu bằng kết quả test kỹ thuật.

Đây vẫn là rig cutout thủ tục từ atlas vẽ tay hiện có, chưa phải bộ animation cuối. Cần người dùng xem lại silhouette, seam, độ gập khuỷu/gối và chuyển động ở kích thước chơi thật. Đổi hướng vẫn là lật ngang 2D, chưa có clip pivot riêng. Finger pose và biến dạng vải chưa có bộ hình riêng. Roll/đu, combat authored, skill và VFX riêng vũ khí không được đánh dấu hoàn thành. Chưa triển khai tính năng tiếp theo và không xuất Windows.
