# Failure recovery QA

Khi hết HP hoặc rơi khỏi map, simulation dừng và hiện hai lựa chọn:

- **Return to latest checkpoint (R):** hồi đầy HP ở checkpoint gần nhất, reset đối thủ liên quan và giữ các bài đã hoàn thành.
- **Choose an unlocked area:** chọn bài tutorial đã mở hoặc khu laboratory / boss scene đã ghé. Khu chưa mở hiện LOCKED và không thể chọn.

Tab/Enter điều khiển menu; Esc từ danh sách quay lại hai lựa chọn, không tiếp tục thế giới khi nhân vật đã chết. P mở settings; đóng settings giữ pause và trả focus về menu thất bại. Danh sách có cuộn và vừa viewport ở text scale 150%.

L giữ snapshot tutorial khi sang laboratory. Quay lại bài cũ giữ frontier mở khóa và lịch sử hoàn thành, đồng thời reset hành động/đối thủ. Grove khôi phục checkpoint cùng proof đã chốt; checkpoint ID không hợp lệ trở về entry an toàn. Retry boss đang đánh khởi động lại trận; chủ động chọn lại bài boss chờ E.

Tiến trình chỉ giữ trong RAM trong phiên ứng dụng hiện tại. Đóng game xóa tiến trình; N tạo tutorial mới. Chưa có save/load tiến trình ra đĩa. Preferences vẫn lưu riêng như trước.

## Verification — 2026-12-01

- 268 regression PASS: baseline 231 và 37 kiểm tra recovery trong `tests/recovery_regression.gd`.
- Kiểm tra cả UI lẫn backend với destination bị khóa/không hợp lệ, freeze, focus, nested settings, retry, replay không nhân đôi lịch sử, chuyển scene thực, checkpoint Grove và failure do rơi.
- Tutorial, Grove, boss và encounter input-only playthrough PASS; sandbox smoke và main-scene startup PASS.
- Ảnh render có kiểm soát để kiểm tra bố cục: [menu thất bại](evidence/failure-recovery.png), [danh sách khu](evidence/unlocked-areas.png). Đây không phải bằng chứng nghiệm thu cảm giác chơi.
- Godot báo lỗi đọc root certificate store của môi trường Windows; không có lỗi script trong các lần kiểm tra runtime.

Nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED theo checklist hiện có.
