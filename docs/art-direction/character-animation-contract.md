# Nhân vật đồng bộ và bộ động tác demo

Tiến độ mới: idle/đi chậm/đi/chạy đã có first-pass painted cutout rig trong scene thử, kèm hold profile/socket. [QA và giới hạn](../trail-body-rig-qa.md). Jump/roll/climb/mantle authored hoàn chỉnh và combat bốn vũ khí chưa xong; demo chưa được duyệt.

## Phạm vi đã duyệt

Người dùng duyệt hướng concept từ ảnh tham chiếu, tiếp tục **Style A — vẽ tay cách điệu**, và yêu cầu đồng bộ nhân vật xuyên suốt di chuyển/leo trèo/chiến đấu với **đao, giáo, nỏ, khiên**. Lấy mẫu 01 làm cơ sở làm việc theo đề xuất vừa duyệt; 02/03 là biến thể trang bị/silhouette tham khảo, không đổi khuôn mặt hoặc tỷ lệ nhân vật khi thay vũ khí.

Đây là phê duyệt để phát triển demo. Model sheet kỹ thuật, animation hoàn chỉnh và asset runtime mới chưa được sản xuất/duyệt cuối. Các nhân vật truyện hoặc ý nghĩa văn hóa chưa được xác minh thêm.

**Gate bắt buộc:** thiết kế skill chiến đấu và bộ hiệu ứng riêng từng vũ khí chỉ bắt đầu **sau khi người dùng duyệt demo**. Không coi duyệt concept trong lượt này là duyệt demo.

## Một nhân vật, một bộ nhận diện

- Giữ tỷ lệ đầu/thân/tay/chân, gương mặt, tóc/khăn, vị trí dải đỏ, chiều dài vạt và chất liệu giữa mọi clip.
- Model sheet trước–nghiêng–sau cùng bảng màu là nguồn chuẩn. Tư thế thay đổi, không tự thay trang phục giữa cảnh hoặc giữa bộ vũ khí.
- Có các anchor: chân/root, hai bàn chân, hai tay, đầu, hông/lưng, điểm cầm và đầu vũ khí. Tay cầm, tay đỡ, chỗ đeo sau lưng phải giải thích được bằng hình.
- Vạt/tua, dây đeo và gùi/phụ kiện không xuyên tay, chân, khiên hoặc bề mặt bám. Giảm chi tiết nếu mất silhouette ở cỡ game thật.
- Cùng một nhịp thở/trọng lượng cơ thể và logic chuyển trọng tâm cho đi, chạy, nhảy, lộn, leo/trèo và đánh. Không ghép các clip tạo sinh riêng lẻ có khuôn mặt/tỷ lệ khác nhau thành một bộ.

## Ma trận locomotion bắt buộc cho demo

| Nhóm | Clip dự kiến | Yêu cầu đồng bộ |
|---|---|---|
| Đứng/chuyển hướng | idle, turn | Nhận diện và chân trụ ổn định, đổi hướng không giật pivot |
| Đi | walk | Tiếp xúc chân rõ, tốc độ bước theo vận tốc thực |
| Đi chậm | slow_walk | Bước ngắn/chuyển trọng tâm riêng; không chỉ giảm playback của run rồi coi hoàn tất |
| Chạy | run, stop | Lean/stride và hãm đà phù hợp motor, tránh foot sliding |
| Nhảy | jump_start, jump_rise, jump_apex, fall, land | Chuyển tiếp theo trạng thái/velocity, không reset tư thế vô cớ ở đỉnh |
| Nhảy đôi/bật tường | air_jump, wall_jump | Giữ nhận diện khi xoay/đổi hướng; không dùng animation để cấp jump budget |
| Lộn | roll_start, roll, roll_recover | Đường cong thân/vũ khí rõ, không tự đồng nhất với dash hoặc tự thêm i-frame |
| Bám/leo tường | wall_grip, wall_climb_up, wall_climb_down | Tay bám đúng mặt tường, nhịp tay/chân theo vận tốc leo |
| Treo mép/trèo lên | ledge_hang, mantle, drop | Neo tay, đủ headroom và điểm đặt chân; mantle bám thời gian physics |
| Bổ trợ hiện có | dash, hurt, dead | Giữ tương thích prototype; tư thế ưu tiên và ngắt hành động phải rõ |

Walk/slow_walk/roll riêng chưa có đầy đủ trong motor hiện tại. Đây là backlog thiết kế/triển khai được yêu cầu, **không phải danh sách đã làm xong**. Double jump, grip/climb, hang/mantle và dash đang có ở mức prototype.

## Chiến đấu cơ bản theo trang bị

| Trang bị | Bộ pose/clip cơ bản cho demo | Chưa làm trong giai đoạn này |
|---|---|---|
| Đao | ready, wind-up, slash/active, recover, return-to-ready | Skill, hiệu ứng đặc trưng, đòn đặc biệt mới |
| Giáo | ready hai tay, wind-up, thrust/active, recover | Skill lao người/quét diện rộng hoặc chuỗi đặc biệt |
| Nỏ | carry, raise/aim, shoot/recoil, reload, lower | Skill bắn nhiều tên/thuộc tính, VFX projectile đặc biệt |
| Khiên | carry/ready, raise, hold, blocked reaction, lower | Skill phản kích/đập khiên hoặc hiệu ứng đặc biệt |

Nỏ phải có tư thế nạp/giương/hướng bắn nhất quán, tay không đổi vị trí giữa frame. Giáo có hai điểm cầm và đầu giáo theo được toàn pha. Khiên có cấu tạo lưng/chỗ nắm, che chắn hợp hướng và không đọc thành chiêng; không dùng hình chiêng làm khiên thay thế.

Đao–khiên là cặp trang bị cần thử kết hợp; giáo/nỏ dùng hai tay nên không vẽ thêm khiên đang giơ trên tay thứ ba. Chưa tự thêm đánh khi đang leo, đỡ đòn khi đang lộn, combo mới hoặc đặc tính đạn. Gameplay chi tiết ngoài các hành động cơ bản sẽ có quyết định riêng.

## Trang bị khi di chuyển và chuyển trạng thái

Yêu cầu bổ sung của người dùng: **có tư thế cầm theo vũ khí khi di chuyển, động tác cất/đeo trước leo–trèo–đu và động tác lấy lại sau khi kết thúc**. Quy tắc chuyển attachment, biến thể theo profile, xử lý ngắt và checklist tại [equipment/traversal contract](equipment-traversal-contract.md). Sheet tay không chưa thay thế các biến thể này; cơ chế đu hiện chưa có trong motor.

| Tình huống | Quy tắc trình bày đề xuất |
|---|---|
| Đi/chạy/đi chậm | Chung locomotion, thay lớp tay/vũ khí và chuyển trọng tâm theo tải |
| Nhảy/lộn | Vũ khí có tư thế an toàn rõ; không xuyên đầu/gối/đất |
| Bám/leo/treo mép | Cất/giữ trang bị để hai tay bám được; không vừa bắn nỏ vừa treo mép |
| Trèo xong/tiếp đất | Trở lại ready hợp trang bị, không pop vũ khí vào tay trong một frame |
| Đổi vũ khí | equip/unequip hoặc chuyển pose có điểm gắn nhất quán; chưa coi là skill |
| Hurt/dead/pause/retry | Ngắt theo state, dọn trạng thái trang bị/VFX tạm; retry quay về trạng thái an toàn |

Các quy tắc cất/đeo cần thử bằng model sheet và scene trước khi khóa vị trí. Khi mang giáo dài, kiểm tra đặc biệt lúc mantle dưới trần và lộn gần đất.

## Contract kỹ thuật Godot

- Actor root ở chân, scale `(1, 1)`, body hiện tại 32×64 logical px. Art mới chưa cho phép đổi collider/tầm đánh để vá một pose.
- Clip xuất tại canvas/pivot cố định; riêng effect hoặc weapon layer có anchor rõ. Mirror hướng không làm đổi collision, hand anchor hoặc hitbox logic.
- Locomotion đồng bộ với vận tốc; climb/mantle với motor. Combat animation đọc startup/active/recovery và fire/reload state khi các module tương ứng được triển khai.
- Damage, projectile spawn, block/parry, jump budget, invulnerability và movement là gameplay authority; không phát sinh chỉ vì frame đẹp hoặc callback animation.
- Không chốt frame count/FPS tất cả clip trước khi thử một vòng động tác; các giá trị 16 clip/46 frame cũ là prototype, không phải cam kết bộ mới đã hoàn tất.

## Trình tự làm demo

1. Khóa model sheet và anchor của một nhân vật, một bộ trang phục.
2. Hoàn thiện locomotion: đi/chạy/đi chậm, nhảy/lộn, bám/leo/trèo; ghi rõ phần nào cần bổ sung motor.
3. Làm bộ chiến đấu cơ bản bốn trang bị và các chuyển tiếp equip/stow/ready, thử đao–khiên cùng nhau.
4. Dựng scene demo ngắn có đoạn phẳng, bậc/đá, mặt bám, mép/trần, mục tiêu tập đánh/bắn/đỡ; dùng feedback tối thiểu để đọc va chạm, giữ prototype feedback đã có nếu cần.
5. Ghi clip kiểm chứng ở kích thước game thật, trái/phải, pause/retry/đổi phím; mời người dùng duyệt **demo**.
6. Sau phê duyệt demo mới mở brief skill và VFX riêng cho từng vũ khí. Nghiệm thu cảm giác chơi/độ khó toàn game vẫn theo checklist riêng.

## Checklist duyệt demo nhân vật

- [ ] Nhận diện/tỷ lệ/trang phục nhất quán trong toàn bộ locomotion và bốn bộ trang bị.
- [ ] Có đủ đi, chạy, đi chậm, nhảy, lộn, leo và trèo; ghi evidence chứ không chỉ tên clip.
- [ ] Chân không trượt, tay bám đúng, vũ khí/khiên không xuyên thân/mặt chơi.
- [ ] Đao, giáo, nỏ, khiên có đầy đủ động tác cơ bản và chuyển trạng thái rõ.
- [ ] Thử đi/chạy/nhảy với mỗi bộ trang bị, cất vũ khí khi leo và trở lại ready.
- [ ] Damage/fire/block timing do simulation quyết định; state có thể ngắt/hủy an toàn.
- [ ] Người dùng duyệt demo; chỉ sau mục này mới bắt đầu skill/VFX đặc trưng.

Danh mục máy đọc được: [animation-plan-v01.json](animation-plan-v01.json).
