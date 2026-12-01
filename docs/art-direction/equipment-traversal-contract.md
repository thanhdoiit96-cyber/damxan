# Cầm, cất và rút trang bị khi di chuyển/traversal

Đây là yêu cầu bổ sung đã ghi nhận cho demo, **chưa phải tính năng runtime đã triển khai**. Áp dụng cho đao, giáo, nỏ, khiên và cho các mẫu vũ khí cụ thể thay thế sau này. Skill/VFX riêng vẫn chờ người dùng duyệt demo.

Cập nhật triển khai từng phần: đã có [technical attachment lab](../equipment-attachment-qa.md) để thử state/socket và gating trên motor leo/trèo hiện tại. Chưa có animation art hoàn chỉnh, inventory, motor đu hoặc catch một tay; các yêu cầu đầy đủ bên dưới chưa tự coi là đạt.

## Body chung, tư thế tay theo trang bị

Sheet locomotion tay không là nguồn body/nhịp chuyển trọng tâm, không phải kết quả cuối cho mọi trang bị. Khi đi, đi chậm, chạy, nhảy và lộn phải thử thêm các hold profile: một tay, hai tay, khiên và đao–khiên. Không gắn một bức đao cố định vào tất cả clip hoặc để hai tay vung chạy như tay không trong khi đang cầm giáo/nỏ.

Vũ khí là asset/layer thay được. Profile cung cấp điểm cầm chính/phụ, hướng lưỡi/đầu, chiều dài/bounds, nơi cất, pose family và đường chuyển tay–chỗ đeo. Khi thay mẫu vũ khí, giữ đúng điểm nắm và kiểm tra bounds, không chỉ thay texture rồi mặc định vừa mọi tư thế.

## Cách mang đề xuất để thử

| Trang bị | Khi đang cầm/di chuyển | Khi cần hai tay bám |
|---|---|---|
| Đao | Một tay, lưỡi hướng an toàn khi chạy/lộn; có thể phối khiên tay còn lại | Cất vào bao/giá đeo ở hông hoặc lưng theo kích thước mẫu; phải có động tác đưa vào chỗ cất |
| Giáo | Hai điểm cầm, đổi góc cán theo tốc độ/không gian | Gài vào đai/giá đeo lưng, toàn thân giáo vẫn hiện; kiểm tra đầu/cán với trần và mép |
| Nỏ | Hai tay đỡ khi ready; tư thế carry khác aim | Hạ nỏ, đeo vào dây/giá lưng; không tự gập nỏ nếu thiết kế chưa hỗ trợ |
| Khiên | Tay giữ/đeo theo thiết kế, không che chân/điểm đáp | Chuyển lên dây/giá lưng; có động tác tháo/luồn tay phù hợp |
| Đao–khiên | Hai tay có vai trò riêng, stride phù hợp tải | Cất cả hai theo thứ tự khả thi, không một lúc dùng cùng một tay cho hai vật |

Vị trí bao, dây và giá đeo là **đề xuất cần thêm vào model sheet**, chưa được xác minh cấu tạo văn hóa/lịch sử. Chúng phải xuất hiện nhất quán cả khi trống và có trang bị. Không mặc định hiển thị cả bốn vũ khí trên lưng khi người chơi chỉ đang dùng một loadout.

## Chuỗi động tác bắt buộc

`CARRY/READY → PREPARE_STOW → STOWING → SECURED → TRAVERSAL_HANDS_FREE → EXIT_TRAVERSAL → DRAWING → RETURN_TO_READY`

- Trước leo/trèo/đu: hạ tư thế chiến đấu, đưa trang bị từ tay về đúng chỗ đeo, xác nhận đã gài/cất rồi mới dùng tay đó để bám.
- Trong khi bám/leo/treo mép/đu/trèo: trang bị vẫn hiện ở chỗ đeo, chuyển động phụ tiết chế, không xuyên thân hoặc mặt tường. Không tấn công/bắn/đỡ bằng trang bị đang cất.
- Sau khi kết thúc: giữ tiếp xúc an toàn cho thân/tay/chân, rời trạng thái cần hai tay, rút đúng trang bị đã dùng trước đó rồi trở lại carry/ready. Không pop vũ khí vào lòng bàn tay.
- Nếu chỉ chuyển bám tường → treo mép → trèo hoặc chuyển giữa các điểm đu: giữ trang bị đã cất, không cất/rút lặp ở mỗi state con.
- Khi rơi hoặc buông bất ngờ: ưu tiên rơi/tiếp đất an toàn. Chỉ bắt đầu rút khi trạng thái tiếp theo cho phép; không bắt nhân vật mất bám hoặc đứng trên không để diễn hết động tác.

Với bắt mép bất ngờ, cần pose chuyển tiếp phù hợp như giữ một tay trong lúc ổn định/cất, hoặc cất trước khi tiếp cận. Cách triển khai cụ thể cần thử trong motor; không thêm độ trễ làm bỏ lỡ bắt mép hoặc giữ người lơ lửng chỉ để chạy animation.

**Đu** đã được đưa vào yêu cầu thiết kế (enter/hang/swing/transfer/exit), nhưng motor đu dây/xà chưa được triển khai. Không đồng nhất ảnh treo mép hiện có với một cơ chế đu đã hoàn tất.

## Các đoạn animation cần author

| Nhóm | Chuyển động cần thấy |
|---|---|
| Cất | Hạ vũ khí, chạm/đưa về bao hoặc dây, gài, nhả tay |
| Chuẩn bị bám | Tay trống tìm điểm bám, chuyển trọng tâm và tải |
| Bám/leo/trèo/đu | Tay tiếp xúc đúng; phần trang bị đeo theo thân |
| Kết thúc traversal | Đặt chân/ổn định hoặc chuyển rơi; giải phóng tay theo trạng thái |
| Rút | Tay tìm điểm cầm, mở/nhả chốt nếu có, kéo khỏi chỗ đeo, chuyển về ready |

Các phase có thể dùng source body chung, nhưng phải có biến thể tay/anchor và thời điểm chuyển attachment cho từng profile. Đao–khiên cần biến thể kết hợp riêng. Số frame/timing sẽ chốt bằng thử chuyển động, không đặt tùy ý từ sheet tĩnh.

## Authority và các trường hợp ngắt

Gameplay sở hữu equipment ID, loadout muốn khôi phục, trạng thái cất/rút và điều kiện cho phép combat. Animation hiển thị quá trình; callback/frame đẹp không tự sinh thêm vũ khí hoặc cho phép damage. Đổi attachment tại một mốc chuyển hợp lệ do state quản lý; mỗi item chỉ có một representation hữu hiệu, không trùng một bản trên tay và một bản trên lưng.

- **Đổi mẫu cùng loại:** đọc profile/grip/bounds mới; không đổi socket ngầm giữa clip.
- **Đổi loadout trong traversal:** cập nhật trang bị muốn dùng sau khi thoát; giữ tay trống, không rút giữa lúc leo/đu.
- **Hurt/dead:** ngắt hợp lệ và giữ một vị trí hiển thị nhất quán; không tạo tấn công hoặc i-frame từ động tác cất/rút.
- **Pause:** đóng băng cả animation và mốc attachment; resume không nhảy phase.
- **Retry/load checkpoint:** về một state mang trang bị an toàn theo loadout; không khôi phục giữa động tác rút/cất hoặc giữa state đu.
- **Đổi hướng:** không làm dây, bao, tay cầm hoặc lớp trước/sau đổi sai bên. Kiểm tra cả trái/phải, đặc biệt khiên và vũ khí hai tay.

## Checklist bổ sung cho demo

- [ ] Đi/chạy/đi chậm/nhảy/lộn với các hold profile, không trượt tay khỏi cán/điểm nắm.
- [ ] Cất trước các đoạn cần tay; item vẫn nhìn thấy ở vị trí đeo hợp lý.
- [ ] Leo/trèo/đu không xuyên vũ khí qua thân, trần, bậc hoặc dây.
- [ ] Chuyển liên tục giữa các state traversal không rút/cất lặp.
- [ ] Thoát traversal có động tác rút và trở về ready; rơi bất ngờ ưu tiên an toàn.
- [ ] Thay một mẫu đao/giáo/nỏ/khiên khác vẫn đúng grip, scale và bounds.
- [ ] Đao–khiên không tạo tay thứ ba hoặc xung đột chỗ cất.
- [ ] Hurt, pause, retry, đổi hướng và đổi loadout không làm mất/nhân đôi/tráo vũ khí.

Những mục này thuộc demo cơ bản; không mở lại thiết kế skill/VFX riêng trước gate duyệt demo.
