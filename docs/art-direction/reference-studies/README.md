# Phát triển concept từ ảnh người dùng — v01

Giữ **Style A — 2D vẽ tay cách điệu** đã chọn. Người dùng đã **duyệt concept để phát triển demo**; model sheet/animation hoàn chỉnh chưa được nghiệm thu. Các board chưa thay sprite hoặc map đang chạy. Yêu cầu đồng bộ động tác và bốn binh khí được ghi tại [contract demo](../character-animation-contract.md).

- [Nhân vật, trang phục, dao và khiên](character-equipment-v01.png).
- [Nhà dài, vật liệu, đồ vật và ý tưởng tương tác](longhouse-props-v01.png).

Đã xem trực tiếp cả 7 ảnh trong `imageToCompare`. Ảnh là tài liệu thị giác do người dùng cung cấp; tên file không đủ xác định niên đại, vị thế xã hội, ý nghĩa hoa văn hoặc sự kiện canon. Chưa có nguồn truyện/chương mới nên trạng thái canon tám chương giữ nguyên.

## Quan sát từ ảnh và cách chuyển thành thiết kế

| Ảnh gốc | Quan sát trực tiếp | Đề xuất dùng trong game |
|---|---|---|
| `trang phục tù trưởng.jpg` | Áo đen tay dài, mảng sọc đỏ ở ngực, dải viền hẹp, khăn đầu, vạt/tua dài | Nhóm hình khối áo ngực và eo; rút gọn tua cho bản di chuyển, giữ biến thể nhiều lớp để nghiên cứu |
| `dao và kiên.jpg` | Dao một lưỡi dài, tay cầm; khiên tròn tối màu nhìn nghiêng; dải vải chéo vai | Blade/shield study, điểm cầm và silhouette; tách rõ khiên khỏi nhạc cụ cồng/chiêng |
| `con gái.jpg` | Trang phục tối dài, dải ngang nhiều màu và gùi đeo sau | NPC mang gùi, nhóm cloth + basket, giữ dáng váy dài khi thiết kế NPC |
| `con gái 2.jpg` | Áo tối, điểm đỏ ở vai và viền tay; váy có dải trang trí ngang | Biến thể viền trang phục NPC; không sao chép gương mặt/người mẫu |
| `nhà dài.jpg` | Mái dài thấp, sàn nâng, nhiều trụ, vách đan, hiên và cầu thang | Cụm nhà dài theo phương ngang, hiên làm tuyến di chuyển; đọc rõ mặt sàn |
| `Vật dụng.jpg` | Sàn/vách gỗ–đan, khung mái, ghế thấp, chum/bát, giỏ và vật treo | Họ vật liệu và bộ prop sinh hoạt; chia foreground/interior để không che actor |
| `Bộ_cồng_chiêng.jpg` | Nhiều đĩa kim loại treo với bề mặt khác nhau, có loại phần giữa nổi | Bộ nhạc cụ/đồ trưng bày theo form quan sát; không tự chuyển thành khiên, quái hoặc đồ đập lấy thưởng |

## Board nhân vật: ba phương án trong cùng style A

**01 / Trail:** silhouette gọn, tua ngắn, đỏ tập trung ở cổ/eo/viền. Đề xuất thử làm mẫu người chơi trước vì ít phần vải vướng tay/chân khi bám và mantle. Chưa phải thiết kế nhân vật chính đã duyệt.

**02 / Guard:** trọng tâm dao–khiên và dải vải chéo; dùng để so sánh tư thế mang trang bị. Có thể phát triển vai trò hộ vệ hoặc biến thể combat sau khi chốt gameplay. Không tự coi trang phục trong ảnh là dấu hiệu phe địch.

**03 / Leader study:** mảng ngực đỏ và khăn đầu rõ hơn, vạt dài hơn. Đây là nghiên cứu silhouette nhiều lớp, chưa gán cho tù trưởng, boss hoặc nhân vật truyện cụ thể.

NPC nữ có hai cách tổ chức viền váy/áo và gùi. Gương mặt là thiết kế mới; không dùng danh tính người trong ảnh. Chi tiết quần lửng, dép, cấu tạo thắt eo, tua rút gọn và bố trí phụ kiện trong concept là phần sáng tạo, không phải chi tiết đã được xác minh từ ảnh.

Dao/khiên cần một sheet kỹ thuật riêng trước khi production: front/side/back, vị trí nắm, chỗ gắn tay và vật liệu. Khiên concept có núm tròn và viền kim loại khá rõ, còn cần rà để tránh đọc nhầm thành chiêng ở kích thước nhỏ; không dùng concept làm bằng chứng cấu tạo lịch sử.

## Board môi trường và tương tác

Giữ mái dài/sàn nâng/nhịp trụ làm hình khối nhận diện. Hiên gỗ tạo đường ngang phù hợp màn 2D, cắt một phần vách để nghiên cứu nội thất. Chum, bát, ghế và gùi là nhóm prop; cồng chiêng là nhóm nhạc cụ riêng.

Các ý tưởng mới, **chưa có trong gameplay**: tủ/kho đóng–mở, tiếp cận bậc hiên, trò chuyện với NPC mang gùi. Không ngầm thêm cơ chế loot chum, phá chiêng hoặc nghi thức từ các hình này.

Ảnh môi trường còn là concept có phối cảnh nhẹ. Trước tile/scene production cần dựng lại mặt sàn/cạnh bậc đúng camera, collider và headroom. Trang phục nhân vật nhỏ trong board môi trường còn khác board nhân vật; khi chọn mẫu phải dùng lại model sheet thống nhất, không coi đó là hai thiết kế đã chốt.

## Phần giữ, phần sáng tạo, phần còn thiếu

- Giữ để phát triển: nhóm vật liệu, phân bố mảng đen–đỏ, dải viền, hình khối dao/khiên, mái dài/sàn nâng và prop quan sát được.
- Sáng tạo có kiểm soát: silhouette chuyển động, tỷ lệ detail để đọc ở cỡ game, bố cục hiên, cách chia lớp cảnh và đề xuất tương tác.
- Còn cần nguồn/duyệt: ý nghĩa hoa văn, trang phục theo vai trò/thời kỳ, cấu tạo vũ khí, chức năng/không gian sử dụng đồ vật và các nhân vật canon.
- Chưa có ảnh cho thú, wildlife, quái hoặc boss; chưa thể gọi thiết kế của chúng là dựa trên bộ tham chiếu này. Những nhóm đó sẽ có brief riêng, tránh lấy tùy tiện nhạc cụ/hoa văn làm monster design.

## Bước thử nên làm tiếp

1. Dùng 01 làm cơ sở làm việc theo đề xuất vừa được duyệt; khóa model sheet trước khi sinh chuỗi frame, giữ 02/03 làm biến thể trang bị/silhouette tham khảo.
2. Làm model sheet trước–nghiêng–sau, pose tay/chân/dao, cùng bảng vật liệu và phần sáng tạo cần xác nhận.
3. Dựng một đoạn hiên/đá/bề mặt bám và một checkpoint ở kích thước game; không thay toàn bộ map.
4. Triển khai locomotion và chiến đấu cơ bản đao/giáo/nỏ/khiên theo contract mới; skill/VFX đặc trưng chỉ thiết kế sau duyệt demo.

Ảnh tạo bằng image_gen tích hợp, đầu vào là các ảnh gốc đã xem. [Provenance và prompt](provenance.md); [manifest SHA256](reference-manifest.json). File ảnh gốc được giữ nguyên; cả ảnh tham chiếu và concept nằm ngoài gói runtime.
