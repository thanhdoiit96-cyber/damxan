# Art bible dự thảo v0.1

Concept tham chiếu đã được người dùng duyệt để phát triển demo. Yêu cầu mới nhất: [nhân vật/animation đồng bộ + đao/giáo/nỏ/khiên](character-animation-contract.md). Skill và bộ VFX riêng từng vũ khí phải chờ duyệt demo; các phần mô tả VFX bên dưới chỉ là nguyên tắc đọc hình, chưa phải nhiệm vụ thiết kế ngay.

Trạng thái: **DRAFT / STYLE_A_SELECTED_FOR_P0**. Người dùng đã chọn hướng A vẽ tay cách điệu; các quy tắc readability tiếp tục áp dụng. Chưa duyệt bộ thử hoặc thiết kế cụ thể. Không coi trang này là bản duyệt trang phục/hoa văn/kiến trúc hoặc danh tính nhân vật.

## Ngôn ngữ chung

Sau bộ ảnh người dùng cung cấp, hướng A được phát triển bằng [reference studies v01](reference-studies/README.md). Palette nhân vật thử ưu tiên charcoal/indigo `#202632`, đỏ trầm `#9C3C38`, viền kem tiết chế `#C6A677`, gỗ `#9A7046` và thép xám `#73777A`; đây là gợi ý thiết kế, không phải màu đo/chuẩn văn hóa từ ảnh. Palette rừng bên dưới giữ làm nền đối chiếu; chưa khóa màu sản xuất.

Một hệ thống dùng chung quy tắc hình khối, cạnh, vật liệu, ánh sáng và độ chi tiết. Không ghép nhân vật pixel, quái vector và nền vẽ tay trong bộ art sản xuất chỉ vì từng asset đẹp riêng. Các placeholder hiện tại được giữ cho đến khi có bộ thay thế đồng bộ.

Thứ bậc hình ảnh: nhân vật/đòn nguy hiểm → điểm đáp và bề mặt tương tác → vật thể gameplay → nền. Nền giảm tương phản/texture theo lớp xa; foreground không che tay bám, bàn chân hoặc telegraph. Đối thủ và vật thể tương tác cần dấu hình học/tư thế ngoài màu sắc.

Palette gợi ý để thử A, không phải màu khóa: xanh than `#172C3C`, xanh rừng `#34575A`, ngọc trầm `#6F9B86`, đất `#8C6246`, ochre `#D6AA62`, sáng ấm `#F0DDAC`. Hiệu ứng thân thiện/parry có thể dùng cyan nhạt, đòn nguy hiểm vàng/cam kèm hình dạng/timing; phải thử grayscale và reduced effects.

## Nhân vật và sinh vật

Hero có silhouette nhanh, hướng mặt/tay/vũ khí rõ; không phụ thuộc vào phụ kiện nhỏ để nhận diện. Lính nhẹ và lính nặng khác tỷ lệ vai, tư thế, nhịp và vũ khí; đổi màu giáp không đủ. Boss có một hình khối chủ đạo đọc được cả lúc chuẩn bị và hồi đòn, không chỉ phóng to lính thường.

Thú đồng hành, thú cưỡi nếu sau này có gameplay, động vật hoang dã và quái phải có bảng vai trò riêng. Không ngầm cấp cơ chế pet/mount từ một hình concept. Sinh vật vô hại cần khác ngôn ngữ đe dọa của quái; mẫu boss thú trong board không tự trở thành boss canon.

Các loài, tên riêng, trang phục, vũ khí và biểu tượng cụ thể cần nguồn/duyệt tương ứng. Không gọi các mẫu fantasy trong board là trang phục hoặc sinh vật Ê Đê xác thực.

## Vũ khí và VFX

Vũ khí chia theo vai trò tầm đánh/nhịp/pose trước, không sản xuất một danh sách lớn chỉ bằng đổi màu. Mẫu kiếm/ngọn giáo/rìu trong board chỉ là bài kiểm tra silhouette. Mỗi loại có điểm cầm, hướng lưỡi/đầu vũ khí, bounds và tư thế gắn tay.

VFX theo event thật: startup/active/recover, hit, parry, hurt, death và traversal. Shape/timing phải còn đọc được khi giảm flash/shake; không dùng bloom dày che mặt chơi. Layer hiệu ứng và hue thống nhất giữa hero, quái và boss; ảnh vệt chém không quyết định hitbox.

## Địa hình và tương tác

Mặt đứng được khớp collider; mặt bám có texture/marking rõ theo quy ước đã có, không phải mọi mảng xanh đều leo được. Cần phân biệt vật nền, vật cản, vật di chuyển được và vật tương tác bằng silhouette, chỗ đặt và phản hồi.

Đối tượng tương tác có tối thiểu trạng thái idle, available/focused, activated, unavailable; chỉ dùng nhóm trạng thái hợp với gameplay thật. Prototype hiện có bề mặt leo/gate/checkpoint; lever/crate/bridge trong board chưa đồng nghĩa đã triển khai.

## Quy cách Godot trước art test

- Giữ root actor tại chân, scale actor `(1, 1)`; body hiện tại 32×64 logical px, tay bám theo motor khoảng 52px. Chưa đổi collider để vừa concept.
- Concept board không xác lập sprite resolution hoặc pixel density. Với A/B có thể vẽ master lớn hơn rồi xuất/hiển thị theo kích thước được thử; phải kiểm tra thực ở body 64px cao trước khi chốt detail.
- Nếu chọn C, chốt một grid/density và camera snapping trong art test riêng; không đơn thuần bật nearest cho toàn bộ SVG hiện tại.
- Frame canvas/pivot cố định trong một bộ clip; giữ hand/foot/weapon markers. Animation đọc simulation, không điều khiển damage hay di chuyển.
- Nền chia sky/far/mid/playfield/foreground; atlas, texture size và filter chốt sau mẫu thử, không tuyên bố đã có ngân sách hiệu năng chính thức.
- File sản xuất dùng ID ổn định và version; metadata có nguồn tạo, license/provenance, trạng thái duyệt, pivot/bounds và clip map.

## Duyệt bộ thử

- [ ] Cùng style cho hero, lính, sinh vật, terrain, vật tương tác và VFX.
- [ ] Hero và đòn đánh đọc được ở kích thước thực, cả trái/phải và trên nền sáng/tối.
- [ ] Startup/active/recovery, hurt/dead, grip/hang/mantle có pose tách biệt.
- [ ] Điểm tay/chân/vũ khí khớp gameplay; không mất điểm đáp do VFX.
- [ ] Reduced effects và grayscale vẫn giữ thông tin quan trọng.
- [ ] Có nguồn cho chi tiết văn hóa định dùng; phần chưa có nguồn giữ DRAFT.
- [ ] Người dùng duyệt hướng hình ảnh rồi mới mở rộng production.

Đây là duyệt art test kỹ thuật/thị giác, tách với nghiệm thu cảm giác chơi/độ khó đang DEFERRED.
