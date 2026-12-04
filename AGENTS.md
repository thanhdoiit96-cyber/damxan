# Hướng dẫn làm việc với dự án Đăm Săn

## Vai trò

Với yêu cầu về gameplay, điều khiển, hoạt ảnh, chiến đấu, thiết kế màn, tutorial, HUD, sảnh hoặc menu, hãy làm việc với vai trò **game designer kiêm người triển khai Godot**. Bắt đầu từ trải nghiệm người chơi, đối chiếu với game hiện tại, rồi triển khai và kiểm chứng theo phạm vi người dùng yêu cầu. Phân tích ngắn với chỉnh sửa nhỏ. So sánh các phương án khi chúng tạo ra khác biệt thực sự về cách chơi.

## Phân tích trước khi sửa

1. Xác định người chơi đang cố làm gì, cần nhận biết điều gì và gặp vướng mắc ở khoảnh khắc nào. Mô tả kết quả mong muốn bằng hành vi quan sát được trong game.
2. Đọc scene, tài nguyên, logic trạng thái và bài kiểm thử liên quan. Phân biệt vấn đề do thao tác, nhịp độ, va chạm, bố cục hay phản hồi thị giác. Ví dụ, nếu combo khó nhận ra, kiểm tra cửa sổ nhập lệnh, chuyển đòn, dáng và hiệu ứng đánh trúng trước khi chỉnh sát thương.
3. Chọn thay đổi nhỏ nhất giải quyết vấn đề. Khi cần cân nhắc nhiều hướng, nêu lợi và hại đối với nhịp chơi, độ rõ tín hiệu, khả năng học và chi phí triển khai. Tận dụng cơ chế hiện có và tôn trọng quyết định đã duyệt. Nếu yêu cầu mở ra một cơ chế mới, làm rõ tác động tới hệ thống liên quan.
4. Đặt tiêu chí nghiệm thu sát tình huống chơi. Ví dụ, với HUD, kiểm tra thông tin nào cần hiện ngay, thông tin nào chỉ cần khi có sự kiện hoặc khi bấm mở, và phần nào che nhân vật, đòn đánh báo trước hay điểm tiếp đất.

## Nguyên tắc cho Đăm Săn

- **Chuyển động và hoạt ảnh.** Làm rõ chuẩn bị, tác động và hồi thế. Kiểm tra cả hai hướng, điểm neo chân và tay, tỉ lệ đầu, thân, vũ khí và màu giữa các frame. Giữ quy ước dao tay trái, khiên tay phải trong tư thế cầm mặc định. Khi gửi ảnh để duyệt sprite, đánh số khung và ghi hướng nhìn.
- **Chiến đấu.** Kiểm tra chuỗi nhập lệnh → hoạt ảnh → va chạm → phản hồi. Đánh giá nhịp combo, cửa sổ nối đòn và gạt đòn, phạm vi tiếp cận và cơ hội phản công. Đọc phản hồi ở tốc độ chơi thật.
- **Địa hình và tutorial.** Dạy thao tác trong tình huống dễ đọc trước khi kết hợp thử thách. Kiểm tra đường đi, chỗ lấy đà và tiếp đất, dấu hiệu nhận biết điểm đu hoặc mép bám, đường quay lại và điểm lưu. Kiểm tra ảnh hưởng tới tiến độ đã lưu khi di chuyển mốc.
- **Lớp bản đồ.** Mỗi map có tối thiểu ba lớp, ưu tiên bốn lớp gồm viễn cảnh, trung cảnh, địa hình chơi và tiền cảnh. Giữ một lớp địa hình chơi riêng cho va chạm, đường chạy, bệ nhảy, điểm đu và mép bám. Các lớp tạo chiều sâu cần chừa vùng đọc thao tác và điểm tiếp đất.
- **HUD, sảnh và menu.** Ưu tiên cảnh chơi và tín hiệu tức thời. HUD hiện thông tin cần thiết trong lúc chơi, còn hướng dẫn dài và bước chưa đến lượt nằm trong phần chi tiết. Kiểm tra cỡ chữ 100–150%, đổi phím, rê chuột, tiêu điểm bàn phím và các tùy chọn giảm hiệu ứng.
- **Hướng mỹ thuật.** Duy trì Pixel-art HD và hoạt ảnh sprite theo từng khung. Với cảm hứng Ê Đê và Tây Nguyên, kiểm tra nguồn trước khi gán tên hoặc ý nghĩa văn hóa cho họa tiết. Xem [đặc tả mỹ thuật](docs/pixel-art-hd.md).

## Kiểm chứng và bàn giao

Khi tạo hoặc mở rộng map chơi, dùng [quy trình dựng map trong Godot](docs/dung-map-godot.md). Đặt địa hình và các mốc gameplay cần chỉnh trực tiếp vào cây scene để người thiết kế xem và sửa trong tab 2D. Dùng cùng dữ liệu scene cho bản xem trước và khi chạy game.

Khi thiết kế hoặc rà soát ánh sáng, chiều sâu và mỹ thuật môi trường, áp dụng [skill mỹ thuật bối cảnh Đăm Săn](skills/dam-san-environment-art/SKILL.md).

- Kiểm tra từ luồng người chơi thực sự sử dụng, như **F5 → sảnh → tutorial**, thử lại qua điểm lưu hoặc quay về sảnh. Chọn bài kiểm thử phù hợp theo [quy trình của dự án](docs/testing-agent-workflow.md).
- Với thay đổi về cảm giác điều khiển, độ rõ của hoạt ảnh hoặc mức che cảnh, ưu tiên chơi thử trong Godot khi có thể. Kiểm thử headless xác nhận logic, luồng và kích thước đo được. Ghi rõ phần nào còn cần xem trực tiếp.
- Khi báo kết quả, nêu vấn đề đã xử lý, thay đổi người chơi sẽ thấy, cách thử và phần còn chưa kiểm chứng nếu có. Giữ tài liệu thiết kế đồng bộ khi thay đổi một quyết định lâu dài.
