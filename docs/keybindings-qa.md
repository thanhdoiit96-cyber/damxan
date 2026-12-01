# Keyboard settings — 2026-12-01

Mở **P → Keyboard controls**. Chọn ô Primary hoặc Alternate của thao tác rồi nhấn phím mới. Có 16 thao tác gameplay/chuyển khu, hai phím mỗi thao tác. Giữ nguyên các input không phải bàn phím nếu có; chưa có giao diện remap chuột hoặc tay cầm.

- Phím trùng bị từ chối và nêu thao tác đang dùng. Muốn chuyển phím đang dùng, đổi thao tác cũ sang phím khác trước.
- Esc hủy lần gán; Esc tiếp theo về Settings. P đóng Settings. P/Esc/Tab/Enter/Backspace được dành cho điều hướng, hủy và xóa.
- Backspace khi gán Alternate xóa phím phụ. Phím chính luôn phải có để tránh vô tình mất thao tác.
- Chỉ nhận phím đơn, không tổ hợp Ctrl/Alt/Meta/Shift+phím; Shift riêng vẫn dùng được.
- Restore default keys khôi phục toàn bộ phím chính/phụ, không xóa settings âm thanh hoặc save tiến trình.
- Keycode vật lý được lưu trong `user://controls.cfg`, schema 1, file tạm rồi đổi tên. File không hợp lệ không áp dụng từng phần; startup giữ default an toàn. Lỗi ghi giữ cấu hình trong phiên và thông báo tại menu.
- HUD thao tác, hint bài học, biển hướng dẫn cơ chế và nút retry cập nhật theo phím chính đã chọn. Menu có cuộn và dùng được ở text scale 150%.

Trong quá trình kiểm tra đã sửa hai mã mũi tên mặc định bị lệch: Move left dùng KEY_LEFT, Move right dùng KEY_RIGHT.

## Verification

- 22 kiểm tra mới PASS: InputMap, conflict/reserved keys, phím phụ, lưu/đọc, file lỗi, lỗi ghi, cancel capture, pause, HUD, panel 150%, input nhảy thực và reset defaults.
- Presentation 29, recovery 37, tutorial 36, movement 17, boss 22, progress save 21 PASS. Tổng 184 regression PASS trong lượt này, cùng tutorial input-only playthrough.
- Bản export được build lại và chạy smoke cho đổi phím/lưu cấu hình qua hai tiến trình QA, bên cạnh các kiểm tra khởi động/recovery đã có. Đây là kiểm tra phạm vi thay đổi; vòng toàn tuyến/profiling vẫn DEFERRED.
- [Ảnh menu](evidence/keybindings.png) ở text scale 150%. Fixture không ghi save tiến trình thật.
- ZIP Windows được cập nhật sau thay đổi. Môi trường còn báo root certificate store và editor settings ngoài workspace; không có lỗi script trong runtime cuối.

Ưu tiên tiếp theo: tiếp tục hoàn thiện màn đại diện và chốt yêu cầu thiết kế trước khi sản xuất art chính thức. Thời điểm quay lại export/profiling: [checklist hoãn](deferred-export-checklist.md).
