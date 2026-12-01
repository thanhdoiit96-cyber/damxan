# Trail 01 — căn tỷ lệ body và kích thước hiển thị v02

Lịch sử v02. Bản sửa mới nhất sau phản hồi về nối khớp và chuyển động: [rà khớp v03](trail-body-joint-audit-qa.md).

Người dùng đã **duyệt trạng thái cất/rút trang bị khi leo**, đồng thời yêu cầu chỉnh tỷ lệ animation và tăng kích thước hiển thị. Phê duyệt này không phải duyệt toàn bộ body, animation hoặc demo. Máy trạng thái EquipmentTransition được giữ nguyên trong lượt sửa này.

## Thay đổi

- Nâng tâm hông từ khoảng 29 lên 35 logical px tính từ chân, tăng chiều dài mỗi đoạn đùi/cẳng chân từ 14 lên 16; chân không còn bị gập quá sâu chỉ để tới điểm đặt chân.
- Thu gọn torso, chỉnh vai/cổ, giảm độ bè của chân/bàn chân. Đầu, vai, eo và hông được căn cùng một hệ tọa độ thay vì kéo từng part rời rạc.
- Tách dải eo và đuôi sash thành UV region riêng, thu ngắn panel phía trước để không che gần hết đùi. Mapping mới ở `body-source-v02.tres` / `body-regions-v02.json`. PNG source giữ nguyên, không tạo hoặc sửa lại bitmap.
- Pha đi/chạy hạ trọng tâm theo stride và ràng buộc tầm chân, tránh kéo dãn texture xương. HANG/MANTLE đưa thân tới điểm tay cố định để tránh cánh tay dài bất thường; tay vẫn giữ mép thật của motor.
- Socket cất trên hông/lưng căn theo body mới; thời gian/trình tự/gating cất–leo–rút không đổi.
- Camera mặc định lab **zoom 1.8 → 3.0**, tăng kích thước hiển thị khoảng 67% ở cùng viewport. Vertical lead **150 → 90**, look-ahead 70 để nhân vật không bị dồn sát đáy màn khi zoom gần.
- Có **View: near / View: wide / Body guides** cùng hàng nút gait. Guides vẽ collider 32×64 và marker tay/chân/hông/vai, chỉ để rà hình, không đổi physics.

Camera chung có thêm `vertical_lead` nhưng mặc định vẫn 150 cho tutorial/lab cũ. Actor scale vẫn `(1,1)`, collider vẫn 32×64, không đổi tuning/main art hoặc map để tăng hình nhân vật.

## Xem thử

Mở **P → Equipment attachment lab** trong project Godot. Mặc định là View: near. Chọn walk/run/slow walk, chuyển trái/phải, cất rồi leo/trèo. Bật Body guides để kiểm tra silhouette/pivot/điểm nắm. View: wide dùng khi cần xem địa hình rộng hơn.

[Ảnh sau căn chỉnh](evidence/trail-body-proportions-v02.png) · [Ảnh trước](evidence/trail-body-rig-before-proportions.png). Ảnh trước là capture cận zoom 3 từ lượt trước; do đó không dùng cặp ảnh này để đo mức tăng 67% của **camera mặc định**. Cặp ảnh giúp xem body và thay đổi framing; hiệu quả zoom mặc định kiểm tra trực tiếp trong scene.

## Kiểm tra

- Rig **30 PASS**: các kiểm tra trước cùng near/wide view, chiều dài chân qua ba gait và tầm tay khi hang/mantle thật.
- Equipment transition 43, navigation 4, movement 17, advanced traversal 37, presentation 29, keybindings 22, recovery 37, guidance 16: **205 PASS**. Tổng **235 assertions Godot PASS**.
- Kiểm tra PNG gốc/hash, 17 UV region nằm trong atlas, JSON/link và ảnh render. Không có lỗi script trong runtime cuối; cảnh báo root certificate store vẫn là giới hạn môi trường.
- Không export/package Windows theo yêu cầu. Skill/VFX vũ khí vẫn chờ duyệt demo; roll/đu và animation authored đầy đủ chưa được coi là hoàn tất.

Đây là bản sửa để người dùng xem lại tỷ lệ, chưa tự đánh dấu chất lượng body/animation là PASS nghiệm thu. Vẫn cần rà seam, finger pose và các chuyển tiếp khi bộ frame/rig tiếp tục hoàn thiện.
