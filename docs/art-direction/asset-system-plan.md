# Hệ asset và thứ tự triển khai

**Ưu tiên mới theo phê duyệt của người dùng:** phát triển một nhân vật đồng bộ, đủ locomotion và bộ cơ bản đao/giáo/nỏ/khiên cho demo. Không mở brief skill/VFX riêng trước khi demo được duyệt. [Contract chi tiết](character-animation-contract.md) thay phạm vi P0 một vũ khí ở bản kế hoạch trước.

Style A đã được người dùng chọn cho P0. Trạng thái thiết kế cụ thể của mọi mục bên dưới: **PLANNED / CHƯA DUYỆT**, trừ concept board là CONCEPT_ONLY. Không gán các mẫu này vào tám chương khi chưa có canon.

| Nhóm / ID dự kiến | Cần quy chuẩn | Mẫu nhỏ trước |
|---|---|---|
| Nhân vật chơi `CHR_PLAYER_*` | Tỷ lệ, silhouette, mặt/hair, body layers, điểm tay/chân | Một thiết kế vô danh, front/side/back và pose gameplay |
| NPC `CHR_NPC_*` | Nhận diện vai trò, tỷ lệ chung, tư thế không chiến đấu | Một mẫu sau khi hero đạt style |
| Vũ khí `WPN_*` | Nhóm vai trò, điểm cầm, silhouette theo hướng và tầm | Đao, giáo, nỏ, khiên: bộ động tác cơ bản cho demo |
| Thú đồng hành `CRE_COMPANION_*` | Vai trò, tỷ lệ, hành vi theo người chơi | Một quadruped study, chưa có cơ chế pet |
| Thú cưỡi `CRE_MOUNT_*` | Có/không gameplay cưỡi, rider anchor và bounds | Chưa làm đến khi phạm vi gameplay được chốt |
| Động vật `CRE_WILDLIFE_*` | Loài/nguồn, dáng và hành vi khác quái | Một động vật nền/hoang dã, species TBD |
| Quái `ENM_CREATURE_*` | Silhouette, locomotion, telegraph, hurt/dead | Một mẫu sau khi xác định vai trò |
| Lính `ENM_SOLDIER_*` | Nhẹ/nặng/tầm xa, silhouette và pose khác nhau | Lính cận chiến nhẹ trước; nặng tiếp theo |
| Boss `BOS_*` | Key silhouette, tỷ lệ, phase cues, khả năng đọc đòn | Một boss study, chưa sản xuất sprite sheet đầy đủ |
| Vật phẩm/đồ vật `ITM_*`, `PRP_*` | Icon, nhặt được hay trang trí, vật liệu | Một đồ vật cùng vật liệu với môi trường |
| Môi trường tương tác `INT_*` | Idle/focused/activated/blocked, dấu tương tác | Bề mặt bám + một gate/checkpoint hiện có |
| Địa hình/nền `ENV_*` | Tiles/modular edges, mặt leo/đứng, parallax và depth | Một cụm đá/vines và hai lớp nền |
| Hiệu ứng `VFX_*` | Shape/time/layer/palette theo event | Giữ feedback prototype cần để test; VFX riêng vũ khí hoãn sau duyệt demo |
| UI art `UI_*` | Icon, panel, font scale và focus | Chỉ điều chỉnh sau khi hình ảnh gameplay đủ thống nhất |

## Lát thử P0 sau khi chọn style

1. Đã chọn A; tiếp theo chốt bảng tham số thẩm mỹ bằng một sheet hero + terrain.
2. Hero: locomotion đầy đủ theo contract mới, gồm đi/chạy/đi chậm/nhảy/lộn/leo/trèo; chưa coi clip prototype cũ là bộ art đã hoàn tất.
3. Bộ động tác cơ bản đao, giáo, nỏ, khiên và chuyển trang bị; thử trên mục tiêu đơn giản trước khi mở rộng lính/sinh vật.
4. Vật thể gate/checkpoint và mặt bám đọc rõ; dùng feedback tối thiểu sẵn có. Chưa thiết kế skill/VFX riêng vũ khí.
5. Đưa vào một scene art test riêng, không thay cả main scene ngay. So sánh ở cỡ game thật, thử text/reduced effects, ghi kết quả art.
6. Sau duyệt demo mới mở skill/VFX riêng vũ khí, rồi mở rộng lính nặng, quái, boss và môi trường tương tác mới theo phạm vi được duyệt.

## Hồ sơ một asset được duyệt

ID + version; vai trò gameplay; source/canon nếu có; source editable và output; kích thước/pivot/anchor; animation/state list; palette/material family; tác giả/công cụ/quyền sử dụng; người duyệt và ngày; ảnh kiểm chứng trong scene. Không dùng độ đẹp của ảnh AI để tự đánh dấu READY_FOR_GAME.

## Tránh sản xuất lại

Không sinh hàng loạt tám chương, mọi vũ khí hoặc boss trước P0. Không gộp thú đồng hành, wildlife và quái vào một nhóm chỉ vì cùng là bốn chân. Không tạo cầu/cần gạt/thùng đẩy như thể cơ chế đã có; asset interaction phải đi cùng contract gameplay riêng khi được triển khai.
