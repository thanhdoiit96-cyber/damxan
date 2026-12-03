# Concept map Tutorial Đăm Săn

**Bản duyệt.** Tuyến đi từ buôn xuống khe thác rồi lên bờ đá, đưa người chơi từ thao tác riêng lẻ tới một đoạn ghép kỹ năng. Cuối tuyến có sân đủ thoáng để đọc đòn của Thú giữ lối. Phòng thử đối thủ là một scene riêng.

[Xem ảnh concept đoạn khe thác](tutorial-khe-thac.png). Ảnh Pixel-art HD ngang 16:9 minh họa địa hình bazan, hai bờ, vòng đu dưới cành cây và thác ở trung cảnh. Tỉ lệ và vị trí vòng trong ảnh dùng để duyệt bố cục. Kích thước va chạm theo số liệu dưới đây.

## Quy ước bốn lớp

| Lớp | Nội dung | Cách đọc khi chơi | Tốc độ theo camera đề xuất |
| --- | --- | --- | --- |
| 1. Viễn cảnh | Trời, các dãy núi xa và sương | Tương phản thấp, hình lớn, màu lạnh. | 0,15 |
| 2. Trung cảnh | Rừng, vách đá xa, thác và dải suối nhìn từ xa | Thác nằm lệch khỏi vòng đu. Mép cảnh xa dịu hơn mép đứng được. | 0,50 |
| 3. Địa hình chơi | Nền đất, bệ, vách, điểm đu, dòng nước nguy hiểm, nhân vật và địch | Đường tiếp đất rõ, viền vách bám ngắn và có hình riêng. Collider, trigger và điểm lưu thuộc lớp này. | 1,00 |
| 4. Tiền cảnh | Dương xỉ, cành hoặc thân cây tối ở mép khung | Chừa vùng nhân vật, vòng đu, mép tiếp đất và đòn báo trước. Các mảng cây ở rìa có thể mờ dần nếu chạm vùng chơi khi camera di chuyển. | 1,15 |

Map kín hoặc đoạn chuyển ngắn có thể gộp viễn cảnh và trung cảnh thành một lớp để còn ba lớp. Lớp địa hình chơi luôn riêng. Chỉ những gì thuộc lớp chơi mới tham gia va chạm. Chỗ có nước gây rơi hoặc sát thương cần dấu hiệu ngay ở lớp chơi, kể cả khi cảnh xa cũng có thác.

## Nhịp tuyến Tutorial

| Khu | Người chơi học hoặc kiểm tra | Địa hình và cách dẫn |
| --- | --- | --- |
| **1. Hiên nhà dài và đường rẫy** | Đi, giữ hướng để chạy, một lần nhảy qua bậc thấp | Đoạn đầu gần phẳng, tầm nhìn xa tới chòi và lối ra rẫy. Để một đoạn thẳng đủ dài chuyển hẳn sang chạy trước khi gặp khe. |
| **2. Bãi tập trên đất đỏ** | Đánh hình nộm và nối đủ combo | Nền bằng. Chừa khoảng trống phía sau hình nộm để có thể đổi hướng. Chỉ hiện gợi ý nối đòn vào đúng cửa sổ nhập. |
| **3. Suối cạn và bệ bazan** | Nhảy đơn qua khe, sau đó nhảy đôi lên bệ | Mép bệ đầu ngang bằng hoặc chênh thấp. Bệ cao cho nhảy đôi có nền thấp bên dưới để đứng lại. |
| **4. Sân canh bên rừng** | Gạt đòn với lính khiên, rồi đọc nhịp lính cung và lợn rừng | Sân bằng, tầm quan sát rộng, tán cây nằm phía sau. Đặt điểm lưu trước trận và dấu dẫn tới khe sau khi kết thúc. |
| **5. Khe thác** | Nhảy giữ C để bám, thử phóng khỏi vòng, sau đó đu và bám mép vách | Vòng đầu nối hai bờ ngang nhau. Vòng cuối gần mặt đá đứng, có dấu mép bám khác với vòng thường. Bệ thấp ở bờ xuất phát dùng để quay lại bằng các bậc ngắn, hoặc thử lại tại điểm lưu. |
| **6. Thềm đá bên kia thác** | Kết hợp né, gạt, phản công với Thú giữ lối | Sân bằng và không có khe. Người chơi thấy boss và lối ra từ điểm nghỉ, rồi chủ động bắt đầu. Kết màn mở đường tìm Mtao Grư. |

## Kích thước blockout đề xuất

Các số dưới đây dùng đơn vị thế giới Godot. Lấy collider nhân vật **32 × 64** làm mốc. Thông số hiện tại cho tốc độ đi khoảng **92 px/s**, chạy tối đa **260 px/s**, sau **1,75 giây** giữ hướng mới chuyển sang chạy. Nhảy đơn đo được khoảng **111 px** lên cao trong bài kiểm thử. Số đó là độ cao của nhân vật, chưa tính biên an toàn khi thiết kế bệ.

| Hạng mục | Khoảng khởi điểm | Cách kiểm tra |
| --- | --- | --- |
| Đường lấy đà đầu màn | 240–320 px thẳng | Giữ một hướng từ đầu đoạn và thấy chuyển sang chạy trước khi tới mép. |
| Khe nhảy đơn | 55–85 px, bệ nhận rộng từ 120 px | Thử cả từ đứng gần mép và khi đang di chuyển. Khe đầu không buộc người chơi giữ chạy đủ 1,75 giây. |
| Bậc nhảy đơn | Cao 35–65 px | Thấy rõ bệ nhận trước khi nhảy và còn chỗ phanh khi chạm đất. |
| Bệ cho nhảy đôi | Cao 125–155 px, bệ nhận rộng từ 140 px | Xác nhận nhảy đơn không tới và nhảy đôi thực hiện được với nhiều nhịp bấm gần đỉnh cú đầu. |
| Khe đu ngang | Bắt đầu từ mẫu 180–200 px đang chạy qua được | Thử bắt vòng cách mép xuất phát khoảng 80–95 px theo phương ngang. Giữ đường từ tay tới vòng thông thoáng và đổi chiều đu an toàn. |
| Đu gần vách | Dùng hình học hiện tại làm mốc, khe 210 px, bờ bên kia cao hơn 105 px, vòng cách vách 77 px theo phương ngang | Thử đu về phía vách để bám rồi nhấn nhảy để lên. Kiểm tra có khoảng trống trên mép và thả tay dẫn về đường thử lại. |

Giá trị đu đang dùng gồm bán kính bắt vòng **126 px** tính từ tay và chiều dài đu tối đa **88 px**. Không suy ra vị trí vòng theo chiều rộng ảnh concept. Khi dựng, thử các mốc trong scene xám rồi mới vẽ vách và tán cây theo vùng chuyển động đã đo. [Địa hình và điểm đu hiện tại](../../data/levels/tutorial_swing_grove.tres)

## Tiêu chí duyệt trước khi vẽ map thật

- Người xem nhận ra bờ đứng được, vòng đu và mép bám ngay từ bờ xuất phát. Phân biệt bằng hình và độ sáng, không dựa riêng vào màu.
- Đường nền, vùng bay và khoảng trống trên mép bám luôn rõ, kể cả khi cả bốn lớp hiển thị. Camera hé đủ bờ nhận mà không làm nhân vật quá nhỏ.
- Người chơi thử lại được từng bước. Nếu rơi xuống bệ thấp, đường quay lại phải trong tầm nhảy hoặc dẫn về điểm lưu. Bệ thấp không cho bỏ qua thao tác đu hay bám mà bài yêu cầu.
- Giữ mốc lưu và thứ tự bài hiện tại trong blockout đầu. Nếu cần chuyển mốc khi dựng, kiểm tra tiếp tục từ dữ liệu lưu cũ trước khi chốt map.

## Bản dựng Godot

Scene `GuidedTutorial` có bốn nhóm `DistantScenery`, `MidgroundScenery`, `GameplayTerrain` và `ForegroundScenery`. Camera theo một tuyến xuyên suốt. Dòng suối hiện qua các khe, thác nằm ở trung cảnh và hệ cọc gỗ dẫn đường lặp lại từ đường rẫy tới chân thềm đá. Vật liệu nền ngả dần từ đất đỏ sang đá. Bệ thấp cạnh khe đầu cho phép nhảy ngược về bờ xuất phát. Ba vòng đu, mép bám và các mốc lưu dùng tọa độ đã kiểm chứng.

## Mỹ thuật đoạn khe thác

Nền Pixel-art HD vẽ theo concept, giữ thác lệch khỏi vùng đu và hòa vào lớp núi qua chuyển độ trong suốt ở rìa. Bề mặt bazan và đất đỏ chạy theo tọa độ thế giới để hoa văn nối qua các mảng đất. Một dải rêu bám theo cao độ mép bệ, cây cổ thụ đặt sau vòng đu và dương xỉ ở thấp trong tiền cảnh. [Thư mục mỹ thuật Tutorial](../../assets/levels/tutorial/)

## Bản chỉnh năm lớp

`NearBankScenery` bổ sung bờ gần giữa trung cảnh và địa hình chơi. Nền xa và lớp thác dùng cùng độ hạt và dải màu. Rìa đá có mảng gãy, rêu và rễ bên dưới vùng va chạm. Cây treo vòng có tán và gốc trọn hình. Nhà dài và cổng cuối tuyến dùng chung vật liệu gỗ, mái tranh và dải họa tiết với cờ dệt. Bản đồ chỉ vẽ cờ chỉ đường. Thông tin điểm lưu xem trong mục **Chi tiết**.

[Nhà dài trong Godot](tutorial-v2-home.png) · [Khe thác trong Godot](tutorial-v2-waterfall.png) · [Cổng đích trong Godot](tutorial-v2-gate.png)

Tín hiệu vượt địa hình dùng dây leo có lá và mỏm đá phủ rêu. Ảnh bám và lớp va chạm lấy cùng mốc để tay, mép trèo và sàn tiếp đất khớp nhau. Viền cỏ cao hơn một chút. Rễ cây, chân cột và bậc thang giao với lớp cỏ và có bóng tiếp xúc.

Viễn cảnh vẽ các đường núi độc lập. Trung cảnh dùng các sprite tán rừng và cụm thác riêng, nhỏ hơn kích thước ảnh nguồn, với chân tán tan vào sương. Tiền cảnh bám theo đáy vùng nhìn của camera để chân bụi cỏ vẫn nằm ngoài khung khi camera hạ xuống hố. [Trên bờ](tutorial-depth-bank.png) · [Khi camera hạ xuống hố](tutorial-depth-drop.png)

Các bệ đầu tuyến có dầm và trụ gỗ đặt trên nền bên dưới. Bụi cây nhỏ bám vào khe đá và đá nhô. Núi xa dùng tông lam xám với đường sương nhẹ, rừng trung cảnh giữ sắc xanh và chi tiết tán. Dưới vực là sương nước. Khi Đăm Săn xuống dưới cao độ 1020, camera dừng bám và cỏ tiền cảnh đã mờ hết. Bệ thấp đầu khe nằm phía trên ngưỡng này để người chơi vẫn nhìn rõ đường quay lại.

Dải núi xa nay dùng sprite riêng có sống núi đan nhau và thung lũng phủ sương. Shader đổi sắc vùng lá vàng sang xanh rừng, giữ độ ấm của vỏ cây. Vách bazan có khe dọc, mặt đá chìm và đá nhô lớn hơn về phía dưới. Phần đá nhô nằm dưới vùng mà người chơi dùng để bám hoặc tiếp đất.

Tiền cảnh hiện dùng cỏ, bụi thấp và hoa đặt theo cao độ các bờ thật. Cụm cây không dịch chuyển theo camera khi nhân vật nhảy. Rễ cây phủ lên mặt cỏ và giao xuống mặt đất, có bóng tiếp xúc ngay dưới gốc. Một vài bướm bay gần các cụm hoa. Sương nước vẫn tạo chiều sâu ở đáy vực.

## Núi xa và bộ đạo cụ tre

Núi xa dùng tông xanh rừng sẫm, ngả lam qua lớp sương. Bệ nhảy, cọc ven đường, cọc mục tiêu và dấu chặn bài dùng chung màu tre, đốt tre và dây buộc. Map khác có thể gọi `deck(canvas, size, support_depth)` và `stake(canvas, foot, height, marked, direction)` trong `scripts/levels/bamboo_art.gd` để đổi kích thước và hướng theo địa hình. Scene của map quản lý va chạm và logic nhiệm vụ.

### Nhịp cao độ của đường chơi

Sau bài combo, các bờ đá đầu tuyến cao dần qua hai khe, rồi hạ qua hai bậc về mép suối. Bờ đáp kế tiếp cao hơn mép lấy đà và có một đoạn đệm trước khi xuống sân tập. Hai bờ đáp trong rừng đu dây cao hơn phần đường theo sau, tạo nhịp đáp rồi hạ thấp trước lần lấy đà kế tiếp. Các sân chiến đấu giữ mặt sàn liền để người chơi tập trung vào đòn đánh và phản đòn. Bộ tre dùng tông xanh ô liu sẫm, xen sắc nâu ở các nan và giữ viền sáng hẹp để đọc được mép bệ.
