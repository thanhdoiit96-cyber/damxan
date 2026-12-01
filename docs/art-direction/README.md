# Chọn art direction — DRAFT / CHƯA DUYỆT

Đã có [Trail 01 model sheet và 20 locomotion key poses](trail-01/README.md) làm baseline dựng animation. Đây là tài liệu authoring, chưa phải atlas/vòng lặp hoặc animation chạy trong Godot. Bộ sheet giữ yêu cầu đồng bộ trang phục và chưa mở skill/VFX riêng vũ khí.

**Cập nhật phê duyệt mới nhất:** người dùng đã duyệt concept tham chiếu để phát triển demo. Nhân vật phải đồng bộ các động tác đi/chạy/nhảy/lộn/đi chậm/leo/trèo và chiến đấu cơ bản với đao, giáo, nỏ, khiên. [Contract + checklist demo](character-animation-contract.md). Skill và VFX đặc trưng từng vũ khí **hoãn đến sau khi demo được duyệt**. Concept approval chưa có nghĩa animation/demo đã hoàn thành.

Người dùng đã chọn **A — 2D vẽ tay cách điệu** cho bộ thử P0. Đây là duyệt hướng phong cách, chưa phải phê duyệt nhân vật, trang phục, vũ khí hoặc sinh vật cụ thể. Các đối tượng trong ảnh là mẫu vô danh để so sánh chất liệu; không phải nhân vật/sự kiện trong sử thi hoặc bản xác thực văn hóa.

Cập nhật tham chiếu: đã xem 7 ảnh người dùng trong `imageToCompare` và tạo [hai board nhân vật–trang bị / nhà dài–đồ vật](reference-studies/README.md). Các board mới cụ thể hóa hướng A theo chất liệu và hình khối trong ảnh, nhưng chưa là thiết kế được duyệt hoặc nguồn canon.

## Kiểm tra điều kiện bắt đầu

| Hạng mục | Trạng thái |
|---|---|
| Gameplay prototype, traversal, combat và boss tutorial | Có baseline để thử asset |
| Checkpoint, recovery, save và đổi phím | Đã triển khai, có regression |
| Build Windows và kiểm tra ngắn | Đã có |
| Luồng test Copilot/Codex | Runner có; Copilot thật còn cần đăng nhập, Codex fallback dùng được |
| Nghiệm thu cảm giác chơi/độ khó | DEFERRED, không tự chuyển PASS |
| Full export playthrough/profiling | DEFERRED theo ưu tiên hiện tại |
| Canon tám chương và chi tiết văn hóa cho art cuối | BLOCKED_CANON, chưa đủ để sản xuất nội dung chính thức |

Đủ để **chọn hướng hình ảnh và làm bộ thử nhỏ**; chưa có cơ sở nói toàn bộ tiền sản xuất đã hoàn tất.

## Bảng so sánh

Xem [concept board v01](style-comparison-v01.png). Ba cột dùng cùng nhóm mẫu và bố cục tương tự: người chơi, lính nhẹ/nặng, sinh vật nhỏ, động vật hoang dã, boss, vũ khí, hiệu ứng và vật thể tương tác.

| Mã | Hướng | Thế mạnh dự kiến | Điểm phải kiểm chứng |
|---|---|---|---|
| A | 2D vẽ tay cách điệu | Chiều sâu rừng/đá, vật liệu mềm, hình ảnh giàu không khí | Giữ silhouette ở kích thước game; chi phí vẽ/đồng bộ nhiều frame và độ nhất quán texture |
| B | Nét mực + mảng phẳng | Tách hình rõ, dễ quy chuẩn đường nét, phù hợp thử rig/cutout | Tránh chuyển động như con rối; môi trường không được quá phẳng hoặc quá nhiều viền |
| C | Pixel art | Ngôn ngữ hình rõ nếu giữ grid/palette nhất quán | Phải chọn density trước; animation/camera/tile/VFX theo grid, không giả định làm nhanh hơn |

**Hướng được chọn: A**, với silhouette rõ và giới hạn texture; có thể lấy nguyên tắc đọc hình của B nhưng không trộn nét mực dày/pixel vào asset vẽ tay. Người dùng chọn A qua câu hỏi so sánh concept trong phiên này. B/C giữ làm phương án tham khảo.

Chọn theo thứ tự: cảm nhận hình ảnh tổng thể → đọc gameplay ở kích thước thật → khả năng làm animation nhất quán → bộ đối tượng đủ đa dạng. Không quyết định chỉ dựa vào một tranh nền đẹp.

## Quyết định cho P0

- Đã chọn style A; không chọn B/C làm style sản xuất trong lượt này.
- Mức cách điệu của cơ thể/gương mặt; độ nghiêm túc của không khí.
- Mức texture/độ dày nét, palette và độ chi tiết khi thu nhỏ.
- Ranh giới mẫu giả định và chi tiết có nguồn được duyệt.

Hiện tại: **STYLE_A_SELECTED_FOR_P0**. Không thay asset đang chạy bằng ảnh concept hoặc sản xuất hàng loạt trước khi bộ thử được duyệt.

## Bộ hồ sơ tiếp theo

- [Art bible dự thảo](art-bible-draft.md): nguyên tắc chung và tiêu chí đọc hình.
- [Danh mục + bộ thử](asset-system-plan.md): đủ nhóm đối tượng và thứ tự sản xuất.
- [Ghi nhận ảnh và prompt](concept-provenance.md): nguồn tạo, giới hạn của concept board.

Bước tiếp theo: dựng một art test nhỏ theo A ở kích thước game, kiểm tra idle/run/attack/grip, một lính, một sinh vật, hai VFX và một cụm tương tác. Chỉ duyệt mở rộng khi chúng cùng ngôn ngữ hình ảnh và không làm mất thông tin gameplay.
