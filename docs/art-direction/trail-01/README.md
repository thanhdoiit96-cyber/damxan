# Trail 01 — model và locomotion baseline

Đã căn lại tỷ lệ ở [body rig v02](../../trail-body-proportions-qa.md): chân dài hơn, hông/vai/eo cân lại, camera lab gần hơn. Người dùng duyệt trạng thái cất/rút khi leo; chất lượng body/animation vẫn đang được sửa và chờ xem lại.

Cập nhật: đã có [source body vẽ tay + rig idle/đi chậm/đi/chạy](../../trail-body-rig-qa.md) trong equipment lab. Các sheet tĩnh bên dưới tiếp tục là reference authoring; rig mới là first pass cutout, chưa biến toàn bộ 20 pose thành clip hoàn chỉnh. Không xuất Windows khi chưa có yêu cầu.

Trạng thái: **BASELINE_FOR_ANIMATION_AUTHORING / CHƯA PHẢI ANIMATION RUNTIME**. Phát triển từ concept 01 đã được duyệt và style A. Chưa tự đánh dấu model sheet kỹ thuật, các clip hoặc demo là đã được người dùng nghiệm thu.

## Hồ sơ chính

- [Model sheet v01](model-sheet-v01.png): góc trước, nghiêng phải, sau, nghiêng trái; chi tiết đầu/áo/eo, bảng màu và sơ đồ marker minh họa.
- [Locomotion key poses v02](locomotion-keyposes-v02.png): 20 pose, thay bản v01 có sai lệch độ dài tay áo.
- [Pose index](pose-index-v01.json): số ô/hàng/cột và ID clip để dựng animation.
- [Provenance + prompt](provenance.md), [hash các artifact](artifacts-v01.json).

## Nhận diện dùng chung

Nhân vật trưởng thành, dáng gọn; tóc đen ngắn, khăn/băng đầu tối với đuôi ngắn. Áo charcoal tay dài đến cổ tay, dải đỏ hẹp ở cổ/cổ tay/gấu, viền vai tiết chế; sash đỏ–nâu, vạt ngắn có tua giới hạn; quần tối đến giữa bắp chân và dép quai nâu. Không dùng mảng ngực đỏ lớn, khiên hoặc áo choàng từ mẫu 02/03 để vô tình đổi model.

Tay áo dài và vị trí cuff ở cổ tay là tiêu chí nhận diện bắt buộc. Không đổi sang áo tay lửng chỉ vì một pose vận động. Các chi tiết sáng tạo của concept vẫn theo ghi chú nguồn trong reference studies, không tự trở thành thông tin văn hóa đã xác minh.

## Danh mục pose

| Hàng | Pose |
|---|---|
| 1 | 01 idle, 02 đi chậm, 03 đi, 04 chạy, 05 hãm dừng |
| 2 | 06 chuẩn bị/bật nhảy, 07 lên, 08 đỉnh, 09 rơi, 10 tiếp đất |
| 3 | 11 bắt đầu lộn, 12 cuộn lộn, 13 đứng lại sau lộn, 14 bật tường, 15 nhảy đôi |
| 4 | 16 bám tường, 17 leo lên, 18 leo xuống, 19 treo mép, 20 trèo lên |

Đây là **mỗi hành động một key pose đại diện**, không phải đủ frame vòng lặp. Chưa có turn/drop/dash/hurt/dead mới trong sheet này; các clip đó vẫn nằm trong kế hoạch chung. Bốn vũ khí cũng chưa được dựng animation trong lượt này.

## Kết quả rà hình và phần cần xử lý khi dựng frame

- Đã giữ palette, sash, tóc/khăn và quần/dép cùng ngôn ngữ hình ảnh. Một lượt sửa riêng đưa tay áo của pose sheet về gần model sheet.
- Model có nhãn FRONT nhưng hướng đầu/thân ở view lớn còn hơi ba phần tư; cần canh lại hướng trực diện khi dựng turnaround kỹ thuật, không dùng tranh làm phép đo orthographic tuyệt đối.
- Tranh có khác biệt nhỏ về nếp vải/tỷ lệ chi tiết; model sheet là ưu tiên nguồn, không coi mọi đường nét trên sheet pose là đã khóa tuyệt đối.
- Slow walk/walk/run có stride khác nhau nhưng cần contact/passing/opposite-contact và in-between để kiểm tra foot sliding.
- Tuck roll cần rà đường cong cột sống/cổ, các khớp và chuyển tiếp; pose đẹp chưa xác nhận va chạm hoặc i-frame.
- Wall jump đang minh họa thời điểm đạp mặt tường; hướng vận tốc rời tường phải do motor quyết định.
- Climb/hang/mantle cần đăng ký chính xác điểm tay và chân theo collider/mép thật. Sơ đồ marker AI chỉ để minh họa, không dùng làm tọa độ runtime.

## Anchor và export

Actor root `(0,0)` tại chân, body 32×64 logical px, center `(0,-32)` và độ cao probe tay hiện tại 52px là dữ liệu từ code. Tọa độ các marker trên từng frame **chưa được author**. Chúng không được suy ra tự động từ chấm tròn/nhãn của ảnh tạo sinh.

Chốt canvas/padding sau khi đo các pose cực trị: lộn, bước chạy, tay vươn và mantle. Giữ pivot ổn định trong bộ body, weapon layer có anchor riêng; không thay scale actor hoặc collider để nhét vào một ô ảnh. Mọi pose sẽ được dựng lại thành frame nguồn sạch, bỏ giấy nền/chữ/grid trước khi thành atlas thật.

## Bước triển khai kế tiếp

Các pose tay không hiện có là base body. Khi dựng vòng locomotion phải bổ sung tay cầm theo trang bị và chuỗi cất–bám/leo/trèo/đu–rút, theo [contract trang bị](../equipment-traversal-contract.md); không bake một vũ khí cố định vào mọi frame. Cần thêm bao/dây/giá đeo nhất quán vào source model trước khi xuất bộ frame có trang bị.

1. Chuẩn hóa turnaround kỹ thuật và marker trên body source.
2. Dựng vòng idle/walk/slow_walk/run có contact–passing–opposite contact, thử trong scene riêng ở kích thước game thật.
3. Bổ sung các pha jump/roll/climb/mantle, đồng thời làm motor cho đi chậm/lộn nếu cần; không coi tên pose là tính năng đã có.
4. Sau locomotion mới mở rộng các động tác cơ bản đao/giáo/nỏ/khiên theo [contract](../character-animation-contract.md).
5. Chỉ sau khi người dùng duyệt demo mới thiết kế skill/VFX riêng từng vũ khí.

Lượt này chỉ tạo art/design artifacts và cập nhật kế hoạch. Không đổi gameplay, save, input hoặc asset runtime; kiểm tra thực hiện là cấu trúc file, JSON/ID, link và hash. Full export/profiling và nghiệm thu cảm giác chơi/độ khó giữ DEFERRED.
# Layered source và pose study v05

Source mới: `assets/sprites/trail_01/body-layered-v02.png`, 16 vùng runtime riêng tại `data/player/trail_01/layers_v02/`, có pelvis/hidden overlaps. [Prompt](layered-source-v02-prompt.txt) · [Provenance](layered-source-v02-artifact.json) · [Cách xem pose/walk và QA](../../trail-layered-pose-review-qa.md). Chưa duyệt, chưa thay gameplay; không coi đây là PSD/layer nét vẽ hoặc bộ animation hoàn chỉnh.
