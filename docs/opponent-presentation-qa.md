# Opponent presentation — 2026-12-01

Guard, Brute và boss tutorial dùng puppet vector gốc thay cho khối màu: Guard giáp xanh và kiếm, Brute giáp nâu và búa, boss giáp tím có mào và dấu phase 2. Đây là thiết kế prototype phi canon.

`scripts/enemies/opponent_visuals.gd` đọc state/facing/velocity từ actor và vẽ animation: chân bước, thở nhẹ, rút vũ khí báo đòn, vung về trước, hạ vũ khí hồi chiêu, ngả khi choáng, gục khi chết và vòng chuyển phase. Telegraph hiện có vẫn được giữ; tư thế vũ khí bổ sung tín hiệu ngoài màu sắc. Không có chớp sáng mới.

Node Visuals được gắn vào scene Guard và boss; Brute kế thừa Guard. Body cũ được ẩn để giữ tương thích các tham chiếu presentation cũ. Visuals không thay collision, damage, timing, AI, unlock hoặc checkpoint. Animation dừng theo pause của scene. Các nét vector là code-native, không cần asset raster hoặc dịch vụ tạo ảnh.

## Verification

- 24 kiểm tra mới trong `tests/opponent_visuals_regression.gd` PASS: đúng role, thay body cũ, đọc năm trạng thái và facing cho ba đối thủ, giữ collision và combat idle.
- Chạy lại combo/AI 27, encounter 23, boss 22, tutorial 36, recovery 37: tổng 169 kiểm tra PASS trong lượt này, 0 failures.
- Tutorial input-only playthrough PASS sau thay đổi.
- [Ảnh render ba đối thủ](evidence/opponents.png) dùng fixture pose để kiểm tra silhouette, không phải bằng chứng nghiệm thu cảm giác chơi.
- Môi trường vẫn báo lỗi đọc Windows root certificate store; không có lỗi script ở các lần chạy cuối.

M4 vẫn IN_PROGRESS. Props, art cuối và profiling chưa hoàn tất. Nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED. Bước M4 tiếp theo: props theo khu để tạo mốc nhận diện đường đi, checkpoint và arena.
