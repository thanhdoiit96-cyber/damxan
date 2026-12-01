# Ghi nhận phản hồi mô hình

Ngày: 2026-12-01. Đây là phản hồi định hướng trên placeholder, không phải mở lại toàn bộ nghiệm thu cảm giác chơi/độ khó đã hoãn.

| ID | Phản hồi người dùng | Trạng thái / xử lý |
|---|---|---|
| FEEL-01 | Cảm giác chơi còn bình thường, cơ bản | OPEN: đã ghi nhận, chưa coi là đạt mục tiêu trải nghiệm. Cần phát triển animation, phản hồi đòn, nhịp màn và lựa chọn chiến thuật rồi đánh giá lại với asset đại diện. Chưa kết luận nguyên nhân chỉ từ placeholder. |
| LEVEL-01 | Cột cao giữa map không thể nhảy qua | FIXED: vật cản tại x=2050 trước cao 200px, vượt độ cao nhảy lý tưởng khoảng 107px. Hạ xuống 64px, giữ collision để thử dash vào tường. |
| BOSS-01 | Boss dễ, phù hợp tutorial hơn màn chính | ACCEPTED_DIRECTION: cấu hình hiện tại được phân loại `tutorial`; HUD ghi TUTORIAL BOSS. Giữ timing/HP/damage hiện có để dạy báo đòn, parry và phản công. Không lấy profile này làm chuẩn boss màn chính. |

## Bằng chứng sửa LEVEL-01

`tests/traversal_regression.gd` chạy Godot 4.7.2 headless, fixed-fps 60: 5 PASS, 0 FAIL, exit 0.

- Nhảy qua cột trái → phải và phải → trái, không dash.
- Từ spawn thực tế, đi qua các bệ, hai khe và cột tới khu đấu bằng move/jump, không teleport, không sửa vị trí trong phần kiểm tra xuyên tuyến.
- Kiểm tra config boss được gán vai trò tutorial và tên hiển thị tương ứng.

Hai kiểm tra cột cục bộ có đặt vị trí ban đầu để cô lập tình huống; kiểm tra xuyên tuyến bắt đầu bằng respawn và chỉ dùng input. Tuyến này là một đường đi hợp lệ đã thử, chưa phải bằng chứng mọi thời điểm bấm nhảy đều thành công.

Chạy lại toàn bộ các suite trước: movement 17, combat 19, combo/AI 27, encounter 23, boss 22, navigation 8, presentation 29 đều PASS. Tổng cộng với 5 kiểm tra mới: **150 regression PASS**. Smoke và hai input-only playthrough vẫn PASS; kết quả boss giữ 777 tick/100 HP, encounter giữ 704 tick/5 HP. Cảnh báo kho chứng chỉ Windows cũ vẫn còn, không có script/runtime error trong lượt cuối.

## Định hướng tiếp theo

1. Xây màn tutorial đại diện có tuyến và nhịp học: movement → né/đánh → combo/parry → hai loại quái → boss tutorial; dùng profile hiện tại cho vai trò hướng dẫn.
2. Nâng chất lượng presentation/animation và nhịp combat theo FEEL-01, giữ thông số có thể chỉnh qua Resource, không tự coi việc thêm hiệu ứng là đã giải quyết cảm giác chơi.
3. Boss màn chính cần thiết kế riêng: pattern yêu cầu đọc vị trí/timing, biến hóa chuỗi và cửa phản công, mức áp lực theo tiến trình; không chỉ tăng HP/damage hoặc rút ngắn telegraph. Chưa triển khai boss màn chính hoặc gán boss vào chương khi thiếu canon.
4. Quay lại [checklist nghiệm thu](playtest-acceptance-checklist.md) khi đủ điều kiện màn chơi/nhân vật/hiệu ứng đại diện. Các mục cảm giác chơi và độ khó vẫn DEFERRED.
