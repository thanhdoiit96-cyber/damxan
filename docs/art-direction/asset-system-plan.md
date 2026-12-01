# Hệ asset và thứ tự triển khai

Style A đã được người dùng chọn cho P0. Trạng thái thiết kế cụ thể của mọi mục bên dưới: **PLANNED / CHƯA DUYỆT**, trừ concept board là CONCEPT_ONLY. Không gán các mẫu này vào tám chương khi chưa có canon.

| Nhóm / ID dự kiến | Cần quy chuẩn | Mẫu nhỏ trước |
|---|---|---|
| Nhân vật chơi `CHR_PLAYER_*` | Tỷ lệ, silhouette, mặt/hair, body layers, điểm tay/chân | Một thiết kế vô danh, front/side/back và pose gameplay |
| NPC `CHR_NPC_*` | Nhận diện vai trò, tỷ lệ chung, tư thế không chiến đấu | Một mẫu sau khi hero đạt style |
| Vũ khí `WPN_*` | Nhóm vai trò, điểm cầm, silhouette theo hướng và tầm | Một loại cận chiến; không chốt kiếm/giáo/rìu theo board |
| Thú đồng hành `CRE_COMPANION_*` | Vai trò, tỷ lệ, hành vi theo người chơi | Một quadruped study, chưa có cơ chế pet |
| Thú cưỡi `CRE_MOUNT_*` | Có/không gameplay cưỡi, rider anchor và bounds | Chưa làm đến khi phạm vi gameplay được chốt |
| Động vật `CRE_WILDLIFE_*` | Loài/nguồn, dáng và hành vi khác quái | Một động vật nền/hoang dã, species TBD |
| Quái `ENM_CREATURE_*` | Silhouette, locomotion, telegraph, hurt/dead | Một mẫu sau khi xác định vai trò |
| Lính `ENM_SOLDIER_*` | Nhẹ/nặng/tầm xa, silhouette và pose khác nhau | Lính cận chiến nhẹ trước; nặng tiếp theo |
| Boss `BOS_*` | Key silhouette, tỷ lệ, phase cues, khả năng đọc đòn | Một boss study, chưa sản xuất sprite sheet đầy đủ |
| Vật phẩm/đồ vật `ITM_*`, `PRP_*` | Icon, nhặt được hay trang trí, vật liệu | Một đồ vật cùng vật liệu với môi trường |
| Môi trường tương tác `INT_*` | Idle/focused/activated/blocked, dấu tương tác | Bề mặt bám + một gate/checkpoint hiện có |
| Địa hình/nền `ENV_*` | Tiles/modular edges, mặt leo/đứng, parallax và depth | Một cụm đá/vines và hai lớp nền |
| Hiệu ứng `VFX_*` | Shape/time/layer/palette theo event | Vệt chém và parry; rồi dust/grip/hurt |
| UI art `UI_*` | Icon, panel, font scale và focus | Chỉ điều chỉnh sau khi hình ảnh gameplay đủ thống nhất |

## Lát thử P0 sau khi chọn style

1. Đã chọn A; tiếp theo chốt bảng tham số thẩm mỹ bằng một sheet hero + terrain.
2. Hero: idle, run, attack ba pha và grip/hang, với đúng pivot/collider hiện tại. Đây là subset thử, chưa thay đủ 16 clip production.
3. Một vũ khí, một lính, một sinh vật nhỏ; kiểm tra cùng mật độ chi tiết và tỷ lệ trên nền.
4. VFX slash/parry và vật thể gate/checkpoint có trạng thái; marker mặt bám phải đọc rõ.
5. Đưa vào một scene art test riêng, không thay cả main scene ngay. So sánh ở cỡ game thật, thử text/reduced effects, ghi kết quả art.
6. Sau duyệt P0 mới mở rộng đủ clip hero, lính nặng, quái, boss và môi trường tương tác mới.

## Hồ sơ một asset được duyệt

ID + version; vai trò gameplay; source/canon nếu có; source editable và output; kích thước/pivot/anchor; animation/state list; palette/material family; tác giả/công cụ/quyền sử dụng; người duyệt và ngày; ảnh kiểm chứng trong scene. Không dùng độ đẹp của ảnh AI để tự đánh dấu READY_FOR_GAME.

## Tránh sản xuất lại

Không sinh hàng loạt tám chương, mọi vũ khí hoặc boss trước P0. Không gộp thú đồng hành, wildlife và quái vào một nhóm chỉ vì cùng là bốn chân. Không tạo cầu/cần gạt/thùng đẩy như thể cơ chế đã có; asset interaction phải đi cùng contract gameplay riêng khi được triển khai.
