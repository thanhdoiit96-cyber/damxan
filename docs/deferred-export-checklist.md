# Export playthrough / profiling — DEFERRED

Theo điều chỉnh ưu tiên của người dùng, chưa dành một vòng đầy đủ cho playthrough toàn tuyến và profiling bản export ở giai đoạn prototype này. Bản đồ, nhân vật và hiệu ứng còn thay đổi; phép đo hiện tại chưa đại diện cho nội dung hoàn thiện.

Ưu tiên hiện tại: cơ chế sử dụng được, Settings/đổi phím, độ rõ của mục tiêu và nội dung màn đại diện. Kiểm tra kỹ thuật ngắn cho thay đổi mới vẫn thực hiện; không dùng trạng thái DEFERRED để bỏ lỗi chặn khởi động, input, save hoặc hồi phục.

## Mở lại khi

- Có màn vertical slice đại diện cùng số lượng đối thủ, props, animation, VFX/audio dự kiến.
- Trước khi giao một mốc demo cho người chơi bên ngoài hoặc chuyển sang sản xuất nội dung rộng hơn.
- Mở sớm phần liên quan nếu xuất hiện tụt FPS, giật, crash, lỗi save hoặc lỗi chỉ xảy ra trong export.

## Checklist quay lại

- [ ] Chơi từ đầu đến cuối trong bản export, không editor, với default và custom keys.
- [ ] Chết/retry/chọn khu, đóng/mở lại ở các checkpoint và màn hoàn thành.
- [ ] Kiểm tra settings, đổi phím, file lỗi và cấu hình từ phiên bản trước.
- [ ] Đo frame time/FPS và bộ nhớ ở cảnh nặng, giao chiến và hiệu ứng dày.
- [ ] Ghi cấu hình máy, độ phân giải, engine/build và kịch bản đo để so sánh.
- [ ] Kiểm tra trên máy Windows khác, gồm cấu hình mục tiêu thấp hơn.
- [ ] Ghi lỗi, sửa lỗi chặn và chạy lại kịch bản bị ảnh hưởng.

Chưa đặt ngân sách hiệu năng chính thức hoặc đánh dấu PASS toàn game. Nghiệm thu cảm giác chơi/độ khó theo [checklist riêng](playtest-acceptance-checklist.md) vẫn DEFERRED.
