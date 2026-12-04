# Đăm Săn — Pixel-art HD và animation sprite

**Đã chốt** phong cách Pixel-art HD và animation theo từng khung sprite. Prototype có sprite PNG hai hướng cho đứng, đi, chạy, nhảy, tiếp đất và leo.

## Lính bị tiêu diệt ngoài Tutorial

Lính khiên và lính cung dùng [atlas ngã chết](../assets/sprites/campaign-soldier-deaths.png) từ Màn 1. Mỗi hàng có ba tư thế mất thăng bằng, đổ người và nằm bất động. Cổng chờ hết hoạt ảnh hạ gục trước khi mở. Lính tập trong Tutorial tiếp tục dùng tư thế quỳ.

Atlas được tạo bằng ImageGen tích hợp với ảnh lính hiện có làm mẫu. Yêu cầu giữ trang phục và vũ khí, mỗi hàng dành cho một loại lính, nhân vật ngã ngửa dần về phía sau và nằm hẳn xuống ở khung cuối. Các tư thế được tách riêng trên nền trong suốt để cắt thành sprite.

## Đứng cầm dao và khiên v04

[Atlas idle](../assets/sprites/player/dam-san-idle-v04.png) có bốn ô **64 × 80 px** mỗi hướng. V03 nâng sáng dải màu da. Chu kỳ thở nhẹ lặp sau **1,2 giây**. Hai hướng dùng hai hàng riêng để dao luôn ở tay trái và khiên ở tay phải. Nhấn **F5**, vào tutorial rồi để nhân vật đứng tại chỗ để xem chu kỳ.

ImageGen tích hợp dùng atlas đi làm mẫu trang bị và idle v01 làm mẫu tư thế. Prompt yêu cầu hai hướng riêng, dao thấp ở tay trái, khiên gỗ ở tay phải, hai chân đặt trên cùng đường chuẩn và bốn nhịp thở nhẹ.

## Dáng đi cầm dao và khiên v03

[Atlas đi](../assets/sprites/player/dam-san-walk-v03.png) có bốn ô **64 × 80 px** cho mỗi hướng, theo thứ tự **chân trái bước → trụ trái → chân phải bước → trụ phải**. Mỗi vòng đi dài **0,8 giây**. Godot chọn hàng trên khi đi phải và hàng dưới khi đi trái, giữ **dao ở tay trái, khiên ở tay phải**. Nhấn **A/D** hoặc **←/→** để bắt đầu đi.

## Chạy chiến đấu v02

[Atlas chạy](../assets/sprites/player/dam-san-run-v02.png) có bốn ô **80 × 80 px** mỗi hướng, theo nhịp trái bước, trụ trái, phải bước, trụ phải. Thân nghiêng tới trước, tay phải giữ khiên gần thân, tay trái giữ dao thấp. Nút thắt khăn bám theo đầu, còn đuôi khăn đổi góc và độ dài nhìn thấy qua từng khung. Tốc độ danh định là **9 khung/giây** ở tốc độ chạy tối đa. Giữ cùng một hướng trên mặt đất **1,75 giây** để chuyển từ đi sang chạy. Thả phím hoặc đổi hướng sẽ đặt lại thời gian giữ.

ImageGen tích hợp dùng atlas đi v02 làm mẫu, với prompt giữ hai hướng riêng, luân phiên chân trụ, hạ dáng chạy và thay đổi nhẹ đuôi khăn.

## Nhảy, lộn và tiếp đất v03

[Atlas nhảy](../assets/sprites/player/dam-san-jump-v03.png) có hai hàng riêng cho hai hướng. Pha bật có ba khung từ rời đất đến thu chân gần đỉnh. Nhả rồi nhấn **Space** trên không để lộn tới qua sáu khung trong **0,32 giây**. Các ô rộng **96 × 80 px** có thêm chỗ cho chân và trang bị khi xoay, các khung cũ trên không được tăng khoảng **10%**. Hướng lộn được giữ từ lúc kích hoạt. Khi chạm đất, nhân vật chùng gối rồi đứng lên trong **0,18 giây**. Một cú nhảy mới có thể ngắt animation tiếp đất.

ImageGen tích hợp dùng tạo hình đã duyệt làm mẫu. Prompt yêu cầu tư thế bật và rơi dễ đọc, hai chân chùng khi chạm đất, thân cuộn qua góc lộn và mở lại, cùng dao tay trái và khiên tay phải.

## Đu qua Grove

Tutorial dùng ba vòng đu trên lộ trình Grove. Khi đến gần vòng, Đăm Săn tự cất dao bên hông và khiên lên lưng. Nhảy rồi giữ **C** trong tầm để bám. **A/D** lấy đà, **Space** phóng theo đà, nhả **C** để buông. Đăm Săn tự rút lại khi tiếp đất. Collider thân quét theo cung đu, và chuyển động dừng nếu va vào địa hình.

Vòng cuối và mép đá tương ứng có dấu xanh. Giữ **C** và đu về phía vách để tự chuyển tay sang mép khi trong tầm và đường chuyển đủ chỗ cho collider. Khi đã treo, có thể thả **C**. Nhấn **Space** để chống tay trèo hoặc **S** để buông.

Lượt đu dùng lại sprite treo hai tay và nối tay với vòng bằng dây đu. Tutorial dùng riêng layout Grove mới. Phòng thử giữ cơ chế leo và trèo qua mép để đối chiếu.

[Atlas tiếp đất sau đu](../assets/sprites/player/dam-san-stored-land-v02.png) có ba khung mỗi hướng. Hai chân chạm đất, đầu gối chùng để hãm lực, rồi thân nhấc lên trong **0,22 giây**. Dao và khiên vẫn ở vị trí cất cho đến khi chuyển sang rút. ImageGen dùng atlas leo và nhảy làm mẫu, với prompt nhấn vào ba mức chùng gối và giữ hai tay rảnh.

[Atlas trên không khi cất trang bị](../assets/sprites/player/dam-san-stored-air-v02.png) có hai khung bật, một tư thế rơi và sáu khung lộn cho mỗi hướng. Dao và khiên ở vị trí cất trong suốt cú nhảy, cú lộn và nhịp tiếp đất. ImageGen dùng atlas tiếp đất và nhảy làm mẫu. Prompt yêu cầu lần lượt nghiêng vào, cuộn người, đảo ngược, mở thân và duỗi chân, với hai tay rảnh.

Sprite khi cất trang bị lớn hơn **8%** ở các tư thế đứng, nhảy, lộn và tiếp đất. Điểm chân và tâm lộn được giữ cố định khi chỉnh tỷ lệ. Các tư thế đu và treo giữ tỷ lệ căn theo điểm bám.

## Thử nghiệm cất trang bị và leo

Trong bản thử leo, giữ **C** gần vách để cất trong **0,4 giây**. Dao về hông trái, khiên về lưng. Hai tay đã rảnh thì dùng **W/S** để leo, **W** hoặc **Space** để trèo qua mép.

[Atlas leo](../assets/sprites/player/dam-san-climb-v02.png) có hai hướng cho cất/rút, bám vách, leo, treo mép và trèo qua. ImageGen dùng tạo hình đứng làm mẫu, với prompt chuyển dao và khiên sang vị trí cất và để hai tay chống, bám. Cất và rút dùng cùng hai khung theo chiều ngược nhau. Di chuyển ngoài vách khi đang cất dùng tư thế tay rảnh tạm thời. Vùng va chạm của thân vẫn do bộ điều khiển địa hình xử lý. Dao và khiên cất là lớp hình ảnh.

[Atlas leo vách v03](../assets/sprites/player/dam-san-wall-climb-v04.png) có hai pha đối bên ở cả hai hướng. Tay phải có vòng đồng, chân phải có đai chàm để đọc rõ bên đang đổi. Ở pha đầu, tay đeo vòng vươn cao và chân không đai co tì vách. Ở pha sau, tay đeo vòng gập xuống và chân có đai co lên. Hai pha đổi ở **5 khung/giây**. Tông da được cân theo idle và tỷ lệ hiển thị bám/leo là **1,18×**. Mũi chân co và bàn tay vươn dùng chung đường tiếp xúc với vách do raycast phát hiện. Khi treo hoặc chống tay trèo qua, lòng bàn tay căn theo mép trên. Collider và quỹ đạo trèo giữ nguyên.

ImageGen tích hợp dùng idle v03 làm mẫu. Prompt quy định vòng đồng chỉ ở tay phải và đai chàm chỉ ở chân phải, sau đó đặt hai dấu này ở độ cao khác nhau theo từng pha. Hai hướng được dựng riêng.

## Chiến đấu v02

[Atlas chiến đấu](../assets/sprites/player/dam-san-combat-v02.png) có hai hướng với dao ở tay trái và khiên ở tay phải. **J** bắt đầu đòn. Bấm lại khi hiện lời nhắc để nối tối đa ba đòn. Chuỗi hình là **chém ngang → chém xéo lên → chém bổ xuống**. Mỗi đòn có ba khung chuẩn bị, ra đòn và hồi thế. Godot chọn khung theo pha va chạm của từng đòn. Hitbox và sát thương lấy từ dữ liệu tấn công hiện có. Có thể bấm J sớm tối đa 0,08 giây trước cửa sổ nối. Mỗi nhát chỉ cộng một hit combo, kể cả khi trúng nhiều mục tiêu. Đòn hụt ngắt chuỗi hit. Bài tập yêu cầu trúng cả ba đòn trong cùng chuỗi.

Bấm **K** mở cửa sổ parry **0,12 giây**. Parry đúng lúc chặn toàn bộ sát thương phía trước và dùng tư thế gạt khiên. Giữ **K** khi đang đứng đất để chuyển sang tư thế đỡ, chỉ nhận **25%** sát thương cận chiến trước mặt. Đòn từ sau lưng bỏ qua khiên. Đỡ thông thường không tính là parry trong tutorial. Các tư thế chiến đấu yêu cầu trang bị đã rút xong.

ImageGen dùng idle và chạy làm mẫu tạo hình. Các prompt yêu cầu lưỡi dao rộng hơn, ba hướng chém và băng cổ tay đỏ cố định ở tay cầm dao. Lưỡi dao được phóng trên các atlas di chuyển và phòng thủ, phần bao dao nhìn thấy cũng được nới ở các khung cất. [Atlas phản ứng](../assets/sprites/player/dam-san-reaction-v01.png) có tư thế lướt, trúng đòn và gục, với phiên bản riêng khi trang bị đã cất.

ImageGen tích hợp dùng atlas đi v01 làm mẫu. Prompt yêu cầu giữ nguyên thân trên và trang bị, bổ sung hai khung chân phía xa bước tới rồi trụ cho mỗi hướng.

## Mỹ thuật

- Dùng cụm pixel có chủ đích để thể hiện khối, ánh sáng và chất liệu. Giữ dáng nhân vật, hướng nhìn và tay cầm dễ đọc ở cỡ camera chơi thật.
- Tách tiền cảnh tương tác khỏi hậu cảnh bằng độ tương phản. Ưu tiên mặt đất, mép bám và dấu hiệu báo đòn. Dùng thư mục `imageToCompare/` để đối chiếu hình dáng và chi tiết nhà dài, trang phục, vật dụng và trang bị.
- Thử khung **128 × 128 px**, thân đứng cao khoảng **80–96 px**, hiển thị ở **2×** trong cảnh duyệt. Đây là thông số thử. Duyệt tại camera gameplay và cửa sổ 1280 × 720 trước khi khóa kích thước hoặc áp dụng cấu hình dựng hình toàn dự án.
- Xuất atlas PNG nền trong suốt, ghi tên clip, thứ tự, thời lượng và tọa độ từng ô. Căn mọi tư thế theo cùng gốc nhân vật; đặt mốc chân trụ cho động tác dưới đất và mốc tay tiếp xúc cho bám, leo. Dùng lọc Nearest cho lớp sprite và kiểm tra cạnh pixel khi camera di chuyển.
- Sprite nhân vật dùng chung bảng màu da nâu ấm, vải chàm, họa tiết đỏ trầm, gỗ nâu và thép xám. Shader cân các dải màu giữa atlas và giữ sắc độ cho bóng đổ, điểm sáng và viền. Ánh báo trúng đòn dùng tông nhẹ hơn để trang phục vẫn dễ đọc.
- Căn tỷ lệ theo vóc dáng đứng ở hai hướng. Dáng đi giảm nhẹ, dáng chạy tăng nhẹ và một số tư thế bật, co người và phản ứng được cân riêng. Chuỗi chém dùng cùng một đường chân chuẩn. Khung co gối của đòn hai tăng nhẹ, còn các khung vung dao của đòn hai và ba giảm nhẹ để giữ vóc dáng nhất quán. Pha trèo điều chỉnh tỷ lệ theo điểm tay bám. Tỷ lệ hiển thị không ảnh hưởng collider.

## Thiết kế clip cho nhân vật chính

| Nhóm | Clip Godot | Tư thế và nhịp cần duyệt |
| --- | --- | --- |
| Đứng và chạy | `idle`, `run` | Idle 4 khung, chuyển trọng tâm nhẹ. Run 8 khung, thấy rõ chạm đất, tỳ chân, bước qua và nhấc chân ở cả hai nửa chu kỳ. Kiểm tra trượt chân ở tốc độ chơi. |
| Nhảy và tiếp đất | `jump`, `fall`, `air_jump`, `land` | Phân biệt lấy đà, vươn lên, rơi và gập gối tiếp đất. Dáng nhảy lần hai đọc được ngay khi đổi hướng chuyển động. |
| Leo trèo | `wall_grip`, `wall_climb`, `ledge_hang`, `mantle`, `wall_jump` | Giữ tay khớp với điểm bám khi đứng yên, luân phiên tay chân khi leo. Mantle có bốn mốc hình từ treo mép đến chống tay, đưa hông qua mép và trở về thế đứng. |
| Né và giao chiến | `dash`, `attack_1`–`attack_3`, `guard`, `parry` | Dáng dash phân biệt với chạy. Mỗi đòn có chuẩn bị, ra đòn và thu đòn. Đỡ giữ khiên sát thân, parry gạt khiên ra phía trước. |
| Phản ứng | `hurt`, `dead` | Hurt đổi dáng ngay khi trúng đòn. Dead phát một lần và giữ khung cuối. |

Ưu tiên duyệt dáng chuyển động và giao chiến ở camera gameplay. `scripts/player/player_visuals.gd` chọn khung tấn công theo pha combat và bốn khung `mantle` theo tiến độ leo qua mép. Thời điểm va chạm, sát thương và dịch chuyển do gameplay điều khiển.

## Tiêu chí duyệt

1. Xem cả hai hướng trên nền sáng và tối, ở cỡ camera gameplay. Kiểm tra chi tiết bất đối xứng trên trang phục và trang bị khi lật sprite.
2. Xem từng khung và tốc độ thật. Kiểm tra chân trụ, tay bám mép, khung đầu/cuối của chu kỳ, độ nét khi camera cuộn và đồng bộ dáng ra đòn với cửa sổ sát thương.
3. Chạy tutorial và phòng thử để kiểm tra chuyển clip khi đổi hướng, tiếp đất, bám/leo, giao chiến và hồi sinh trước khi thay hình prototype.
## Giao diện trong Godot

- **Sảnh** mở khi nhấn F5. Bên trái là tên game và các nút điều hướng. Khi có lượt chơi đã lưu, sảnh hiện điểm tiếp tục và số bài đã hoàn thành.
- Nền sảnh nhìn từ trong nhà dài qua ô cửa gỗ ra núi và mặt trời. Tấm khiên và dao của Đăm Săn treo cạnh cửa. Thấp hơn là ghế gỗ dài, ché, gùi và tấm vải. Góc tối bên trái dành cho menu. [Ảnh nền sảnh](../assets/ui/dam-san-longhouse-interior.png) · [Tư liệu ghế gỗ Ê Đê](https://daklakmuseum.vn/tin-tuc-su-kien/bai-viet/suu-tap-ghe-cua-nguoi-ede)
- **HUD** đặt sinh lực và hồi chiêu ở góc trên trái, mục tiêu đang làm và phím gợi ý ở góc trên phải. Nút **Chi tiết** mở hướng dẫn đầy đủ, điểm lưu và các bước khác. Phản hồi đòn đánh xuất hiện gần giữa màn hình.
- Thanh sinh lực đỏ hiển thị lượng máu thật ngay khi trúng đòn, kèm vệt đồng chỉ phần máu vừa mất. Hai thanh Lướt và Gạt nạp theo hồi chiêu thực, với dấu hình thoi khi sẵn sàng.
- Chế độ **HUD gọn** mặc định ẩn hàng Lướt và Gạt khi cả hai kỹ năng sẵn sàng. Tắt chế độ trong Cài đặt nếu muốn luôn thấy hai thanh hồi chiêu.
- **Cài đặt** có bốn tab gồm Âm thanh, Cài đặt phím, Trợ năng và Hình ảnh. Âm thanh có ba mức riêng cho tổng, nhạc nền và hiệu ứng. Trợ năng có cỡ chữ 100%, 125% và 150%. Hình ảnh có chọn chế độ cửa sổ hay toàn màn hình và độ phân giải 16:9 cho chế độ cửa sổ. Phím Tab đổi tiêu điểm, Esc quay lại và P mở cài đặt.
- Bảng màu dùng chàm đen `#161923`, nền bảng `#24222E`, ngà `#F0E3C9`, đỏ đất `#A94E43` và xanh ngọc `#8BC2AC`. Dải hình thoi do dự án vẽ dựa trên cách bố trí dải màu của thổ cẩm Ê Đê. [Bảo tàng Đắk Lắk](https://daklakmuseum.vn/giao-duc/bai-viet/det-tho-cam--nghe-thu-cong-truyen-thong-cua-nguoi-ede?lng=vi)
- Mô tả tạo ảnh gồm gian trong nhà dài, khung cửa ấm màu bình minh, nhiều lớp núi Tây Nguyên, vách tre đan và hai món vũ khí gợi từ sprite Đăm Săn. Ảnh ngang 16:9 theo phong cách Pixel-art HD. [Tư liệu nhà dài Ê Đê](https://cdt.gov.vn/data/nha-dai-e-de)
## Ánh sáng và chiều sâu của bối cảnh

Tham khảo *Ori and the Blind Forest* ở cách ánh sáng dẫn mắt và sương tách các lớp cảnh. Áp dụng bằng tạo hình pixel-art HD của Đăm Săn, với đất ba-zan, núi rừng Tây Nguyên và những vật liệu như tre, gỗ, đá.

- **Viễn cảnh và trung cảnh.** Dùng núi xanh sẫm ngả lam với chi tiết vừa phải. Tách các dãy núi và tán rừng bằng sắc độ, sương và hình dáng riêng. Duy trì sự tiếp nối của đường chân trời khi camera di chuyển.
- **Lớp địa hình chơi.** Tập trung tương phản ở nhân vật, mép đáp và điểm đu. Cho rêu và cỏ bắt sáng nhẹ ở mặt trên. Giữ mặt vách tối hơn, xen dương xỉ ở các gờ và hốc đá.
- **Tiền cảnh và chân vực.** Dùng bóng cây thưa để tạo khung. Neo sương thấp theo địa hình và cho sương dày dần xuống đáy vực. Kiểm tra trong Godot khi đứng trên bờ, khi nhảy và khi camera dừng theo cú rơi.

Quy trình triển khai và kiểm tra dành cho agent nằm trong [skill mỹ thuật bối cảnh Đăm Săn](../skills/dam-san-environment-art/SKILL.md).
