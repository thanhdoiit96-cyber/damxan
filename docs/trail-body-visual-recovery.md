# Trail 01 — v03 bị từ chối, dựng lại nền tảng hình ảnh

Cập nhật sau lượt dựng lại: [bộ lớp và scene rà pose/walk v05](trail-layered-pose-review-qa.md) đã có để xem trực tiếp. Source mới có pelvis riêng và overlap khớp. Nội dung bên dưới là lịch sử chẩn đoán v03 và thử nghiệm mesh đã loại; v05 vẫn chưa được người dùng duyệt.

Ảnh người dùng cung cấp là bằng chứng quyết định: [v03 thực tế](evidence/trail-body-v03-user-rejected.png). Hông–đùi bị rời, tư thế chân khuỵu, tay buông cứng, grip và vũ khí thiếu tự nhiên. Bản v03 không đạt. 141 assertions chỉ đo tọa độ/trạng thái, không chứng minh chất lượng hình ảnh. Nhận định trước đó về việc sửa xong khớp là quá sớm.

## Đã thực hiện trong lượt rà lại

- Đánh dấu v03 `REJECTED_BY_USER_POSE_JOINTS_AND_IMAGE_QUALITY` trong decision và QA; giữ phê duyệt riêng cho FSM cất/rút.
- Dựng một ảnh cơ thể liền mạch mới theo model sheet bằng built-in imagegen: `assets/sprites/trail_01/body-connected-v01.png`. Đây là ảnh nguồn thử nghiệm tĩnh, chưa duyệt, chưa phải sprite animation. Giữ nguyên RGBA từ công cụ, không chỉnh bitmap bằng Python. Python/Pillow chỉ đọc alpha để kiểm tra nền trong suốt.
- Thử mesh liên tục và skinning hai trọng số theo khoảng cách: `scripts/player/trail_connected_skin.gd`, `trail_mesh_preview.gd`, `data/player/trail_01/connected-skin-v01.json`. Capture ba tốc độ cho thấy vải bị kéo và bàn chân méo. **Thử nghiệm này cũng không đạt**, không thay rig trong Equipment attachment lab.
- Tạo scene đối chiếu nguồn tĩnh `scenes/levels/sandbox/body_anatomy_review.tscn`; mở scene này và F6. [Bảng đối chiếu](evidence/trail-body-anatomy-recovery-v01.png). Đây là bước kiểm tra anatomy, không phải demo chuyển động mới.

## Nguyên nhân kỹ thuật và mỹ thuật

Bộ atlas cũ có các mảnh áo/quần kết thúc bằng mặt cắt phẳng, không có pelvis nối thân với hai đùi và thiếu vùng chồng lấp phù hợp khi xoay. Ánh xạ hai pivot khớp đúng về toán học vẫn không đảm bảo pixel có alpha ở vùng nối. Tỷ lệ các phần được co kéo độc lập và điểm nắm vũ khí cố định không tạo được một pose có trọng lượng tự nhiên. Test chỉ đo khoảng cách xương nên bỏ qua các lỗi đó.

Một ảnh toàn thân liền mạch cũng chưa đủ để tự động tạo animation: phần tay che áo và vạt áo che đùi cần có lớp ảnh phía dưới được vẽ bổ sung. Mesh theo khoảng cách không hiểu occlusion, chất vải hoặc cấu trúc khớp nên bị kéo hình. Không đưa nó vào runtime như một bản sửa đã đạt.

## Trình tự sửa bắt buộc trước khi mở rộng

1. Dựng source có layer riêng: head/neck, torso, pelvis, upper/lower limbs, hands/feet, sash/cloth; vẽ đủ phần nằm khuất và overlap tròn tại khớp. Dùng tỷ lệ cố định từ một body chuẩn. Ảnh mới hiện chỉ là chuẩn nhìn, chưa có các layer đó.
2. Làm một pose đứng và một pose cầm đao tự nhiên; kiểm tra ảnh cỡ lớn cả hai hướng trên nền sáng/tối. Vai–khuỷu–cổ tay và hông–gối–cổ chân phải nối bằng hình ảnh, không chỉ guides.
3. Chỉ sau đó làm một chu kỳ walk có contact/down/passing/up rõ ràng; rà hông, trụ chân, vung tay, góc bàn chân, nhịp và silhouette bằng playback chậm. Chưa nhân sang run, climb hoặc các vũ khí còn lại khi walk chưa đạt.
4. Sau đánh giá hình ảnh mới chạy regression để bảo vệ collider, input và equipment FSM. Test kỹ thuật không thay thế gate chất lượng hình.

Không tự đánh dấu anatomy source, mesh experiment hoặc demo được duyệt. Không export Windows. Chưa có bản animation thay thế đạt chất lượng trong lượt này; runtime cũ vẫn còn các lỗi người dùng đã chỉ ra.

## Prompt nguồn mới

Built-in imagegen; reference: `docs/art-direction/trail-01/model-sheet-v01.png`. Prompt yêu cầu một nhân vật toàn thân liền mạch nhìn nghiêng phải, tư thế đứng thư giãn thẳng tự nhiên, chân dài khoảng bảy đầu, đủ pelvis và khớp nối, cùng trang phục charcoal/red/cream và sandal, không vũ khí/chữ/nền/bóng, alpha thật. Hai tay và hai chân tách vừa đủ để xem anatomy. Đây là generation theo reference, không sửa ảnh screenshot của người dùng.

Source được lưu nguyên tại đường dẫn dự án phía trên; không dùng CLI/API fallback. Bản mesh thử được giữ tách biệt để ghi lại hướng đã loại, không coi là asset production.
