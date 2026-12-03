---
name: dam-san-environment-art
description: Thiết kế và rà soát bối cảnh pixel-art HD của Đăm Săn trong Godot, tập trung vào tương phản sáng tối, lớp chiều sâu, sương, vách đá và thực vật.
---

# Mỹ thuật bối cảnh Đăm Săn

Đọc [đặc tả pixel-art HD](../../docs/pixel-art-hd.md) trước khi chỉnh bố cục hoặc ánh sáng. Tham khảo *Ori and the Blind Forest* ở cách dẫn mắt bằng các mảng sáng tối, tách lớp bằng sương và dùng bóng cây làm khung cảnh. Tạo hình, bảng màu và chi tiết môi trường theo bối cảnh Đăm Săn.

1. Xác định thứ người chơi cần thấy trước ở mỗi đoạn, như nhân vật, mép đáp, dây leo hay tín hiệu đánh. Dành tương phản cục bộ rõ nhất cho các điểm đó. Kiểm tra cả bản màu và bản thang xám ở kích thước hiển thị trong game.
2. Dùng ít nhất ba lớp, ưu tiên viễn cảnh, trung cảnh, địa hình chơi và tiền cảnh. Cho mỗi lớp một hình dáng, dải sáng tối và tốc độ parallax phù hợp. Giữ sương chân vực theo tọa độ map và thử khi camera đi theo cú nhảy hoặc dừng ở giới hạn rơi.
3. Bám thực vật vào hình khối. Đặt rêu dọc mặt trên, cỏ mọc thành cụm trên gờ và dương xỉ ở những hốc rộng. Đa dạng mật độ và chừa mặt đá hở. Giữ cụm trang trí ngoài đường đọc của mép nhảy, điểm bám và bờ đáp.
4. Kiểm tra cảnh trong Godot ở độ phân giải chơi thực, tại chỗ chuyển đoạn, đỉnh cú nhảy và lúc rơi. Nếu chỉnh bố cục va chạm hoặc tín hiệu dẫn đường, chơi lại đoạn liên quan và thử từ checkpoint.
