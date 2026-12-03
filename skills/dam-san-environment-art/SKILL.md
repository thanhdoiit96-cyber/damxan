---
name: dam-san-environment-art
description: Thiết kế và rà soát bối cảnh pixel-art HD của Đăm Săn trong Godot, tập trung vào tương phản sáng tối, lớp chiều sâu, sương, vách đá và thực vật.
---

# Mỹ thuật bối cảnh Đăm Săn

Đọc [đặc tả pixel-art HD](../../docs/pixel-art-hd.md) trước khi chỉnh bố cục hoặc ánh sáng. Tham khảo *Ori and the Blind Forest* ở cách dẫn mắt bằng các mảng sáng tối, tách lớp bằng sương và dùng bóng cây làm khung cảnh. Tạo hình, bảng màu và chi tiết môi trường theo bối cảnh Đăm Săn.

Lấy **concept và tạo hình đã được người dùng duyệt** làm chuẩn cho cảnh trong game. Trước khi dựng, mở ảnh duyệt và ghi lại các đặc điểm cần khớp ở đoạn đang làm, như dáng tán và rễ cây, hình dòng nước, kết cấu cầu, vật liệu cọc, dải vải, bóng sáng và khoảng trống của tuyến chơi. Dùng ảnh đã duyệt làm tham chiếu trực tiếp khi tạo asset mới. Khi dựng xong, chụp từ camera chơi thật và đặt cạnh concept để rà các sai khác dễ thấy. Giữ nhận diện của tạo hình đã duyệt khi điều chỉnh theo collider, tầm nhảy hoặc góc camera. Nếu một sai khác lớn còn cần thiết, nêu rõ lý do và xin duyệt trước khi thay tạo hình.

1. Xác định thứ người chơi cần thấy trước ở mỗi đoạn, như nhân vật, mép đáp, dây leo hay tín hiệu đánh. Dành tương phản cục bộ rõ nhất cho các điểm đó. Kiểm tra cả bản màu và bản thang xám ở kích thước hiển thị trong game.
2. Dùng ít nhất ba lớp, ưu tiên viễn cảnh, trung cảnh, địa hình chơi và tiền cảnh. Cho mỗi lớp một hình dáng, dải sáng tối và tốc độ parallax phù hợp. Giữ sương chân vực theo tọa độ map và thử khi camera đi theo cú nhảy hoặc dừng ở giới hạn rơi.
3. Bám thực vật vào hình khối. Đặt rêu dọc mặt trên, cỏ mọc thành cụm trên gờ và dương xỉ ở những hốc rộng. Đa dạng mật độ và chừa mặt đá hở. Giữ cụm trang trí ngoài đường đọc của mép nhảy, điểm bám và bờ đáp.
4. Kiểm tra cảnh trong Godot ở độ phân giải chơi thực, tại chỗ chuyển đoạn, đỉnh cú nhảy và lúc rơi. Nếu chỉnh bố cục va chạm hoặc tín hiệu dẫn đường, chơi lại đoạn liên quan và thử từ checkpoint.
5. Kiểm tra hai đầu map ngay khi camera chạm giới hạn. Cho vách, tán cây hoặc mặt đất tiếp tục ra ngoài khung hình. Với sương và mây, dùng các dải có mật độ và tốc độ trôi khác nhau, tránh đặt lớp dày trước mép nhảy hoặc dấu báo đòn.
