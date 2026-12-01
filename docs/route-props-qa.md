# Route props — DRAFT / CHƯA DUYỆT

Biển chỉ hướng, cột đèn điểm nghỉ và cọc cờ đấu trường là phác thảo prototype phi canon. Chúng chưa chốt phong cách mỹ thuật, kiến trúc, vật liệu hoặc biểu tượng văn hóa cho game chính thức. Nhân vật, đối thủ, vũ khí và hiệu ứng hiện tại cũng giữ trạng thái phác thảo chưa duyệt.

Scene `scenes/levels/props/route_props.tscn` cung cấp vị trí và tiêu đề chỉnh được trong Inspector. Script `scripts/levels/route_props.gd` chỉ vẽ vector phía sau actor. Không có collision, trigger, ánh sáng nhấp nháy hoặc logic mở khóa. Cột đèn dùng hình tròn + REST khi chưa là checkpoint hiện tại, hình thoi + ACTIVE khi trùng spawn_position. Các checkpoint bài học đầu tuyến vẫn dùng marker tutorial đã có.

Biển phân biệt đoạn nhảy, practice, lối leo Grove, canopy và arena; cọc cờ đánh dấu hai đấu trường. Không thay geometry hoặc vị trí checkpoint authored. Áp dụng trong laboratory và tutorial kế thừa; boss sandbox riêng chưa trang trí thêm ở bước này.

## Verification — 2026-12-01

- 11 kiểm tra props PASS: lớp vẽ, không collision, đủ nhãn, năm điểm nghỉ khớp checkpoint authored, cập nhật ACTIVE và không mở khóa tiến trình.
- Chạy lại tutorial 36, recovery 37, movement 17, advanced traversal 37: 127 PASS. Tổng lượt này 138 regression PASS.
- Tutorial và Grove input-only playthrough PASS.
- [Ảnh Grove](evidence/route-props.png) là render có kiểm soát để kiểm tra bố cục; không phải nghiệm thu cảm giác chơi.
- Lỗi root certificate store Windows của môi trường vẫn xuất hiện; các lần chạy cuối không có lỗi script.

M4 vẫn IN_PROGRESS. Nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED. Bước tiếp theo được đề xuất: save/load tiến trình ra đĩa để giữ checkpoint và khu đã mở sau khi đóng game, với xác thực schema/ID và xử lý file lỗi.
