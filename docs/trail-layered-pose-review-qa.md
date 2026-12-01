# Trail 01 — bộ lớp mới, pose và walk để rà hình v05

Bản kế tiếp: [v06 cân tỷ lệ và nhịp bàn chân](trail-proportion-foot-review-v06.md). Người dùng tạm chấp nhận dáng v05 nhưng yêu cầu sửa đầu/chân và bàn chân theo frame; đây chưa phải phê duyệt đầy đủ.

Đã dựng lại source và một scene rà hình riêng theo phản hồi v03. **Chờ người dùng xem lại**, chưa đánh dấu body/demo được duyệt và chưa thay rig trong gameplay.

## Xem trực tiếp

Trong game: **P → Equipment attachment lab → Body pose review**. Hoặc mở `scenes/levels/sandbox/trail_pose_review.tscn` trong Godot rồi F6.

- `stand`: pose đứng, gối thả lỏng nhẹ, bàn chân trên cùng mặt đất.
- `dao_ready`: khuỷu gập, tay ở trước hông; đao là hình kiểm tra điểm nắm, chưa phải thiết kế vũ khí.
- `walk`: một chu kỳ đi bộ tại chỗ khi cầm đao, gồm contact/down/passing/up ở hai nửa chu kỳ. Chưa nối vào motor di chuyển ngoài map.
- `Play / pause`, `0.25x / 1x`, kéo thanh phase 0–1 để rà từng pha, `Joints` để đối chiếu điểm xương.
- Hai nhân vật cùng pha: hướng phải trên nền tối và hướng trái trên nền sáng. `Equipment lab` quay lại lab cũ.

[Pose đứng và cầm đao hai hướng](evidence/trail-layered-poses-v05.png) · [Tám pha walk](evidence/trail-layered-walk-v05.png) · [Scene rà hình ở cỡ lớn](evidence/trail-layered-review-stage-v05.png).

## Ảnh nguồn và lớp

`assets/sprites/trail_01/body-layered-v02.png` được tạo mới bằng **built-in imagegen**, theo `body-connected-v01.png`. PNG RGBA được lưu nguyên, không chỉnh bitmap bằng Python. Có 16 vùng: head/neck, torso, **pelvis nối thân–đùi**, cloth/sash, upper/fore/hand gần và xa, thigh/shin/foot gần và xa. Đầu mảnh tay/chân có phần bo kín để chồng lấp; torso/pelvis che các gốc chi. Không dùng mesh kéo vải của thử nghiệm đã loại.

Mỗi vùng có AtlasTexture riêng trong `data/player/trail_01/layers_v02/`. Điểm khớp và UV được ghi tại `data/player/trail_01/layered-registration-v02.json`; có thể chỉnh đăng ký source ở đây. Đây là các lớp runtime theo vùng atlas, **không phải PSD hoặc file layer nét vẽ**. Các điểm ban đầu được đọc từ alpha rồi kiểm tra qua render thực tế. Python/Pillow chỉ đọc alpha và ghi metadata/resource văn bản.

Tay/chân xoay và scale đều theo hai điểm nguồn; không bóp riêng chiều ngang. Head/torso/pelvis/cloth giữ tỷ lệ ảnh khi đặt vào body. Đã tính độ sâu từ cổ chân tới đế sandal theo từng ảnh, tránh đặt đế dưới mặt đất. Source mới và rig mới nằm riêng; không sửa collider hoặc FSM cất/rút đã duyệt.

Prompt đầy đủ: [layered-source-v02-prompt.txt](art-direction/trail-01/layered-source-v02-prompt.txt). Hash/provenance: [artifact](art-direction/trail-01/layered-source-v02-artifact.json).

## Kiểm tra và bằng chứng

`tests/trail_pose_visual_regression.gd` chạy bằng renderer OpenGL thật, **không dùng headless**. Đạt **15 assertions**: 16 vùng có pelvis, các khớp/head/neck thuộc cùng một thành phần alpha kết nối với thân, giới hạn tầm chân, khớp vị trí và vận tốc bàn chân khi nối vòng. Kiểm tra stand, dao_ready và 32 pha walk, cả hai hướng (68 pose render). Đây là kiểm tra liền hình kỹ thuật; không chứng minh dáng đẹp hoặc chuyển động đã tự nhiên.

Test render đã bắt lỗi vượt tầm chân và thay đổi vận tốc tại đầu vòng của bản nháp; đã sửa quỹ đạo nâng chân sang sine bình phương, chỉnh độ nhún thân và tầm tiếp đất rồi chạy lại. Báo cáo cuối: [visual log](evidence/trail-layered-visual-test-v05.log).

Equipment transition **43 PASS**, navigation **4 PASS**; tổng cùng render là **62 assertions PASS**. Hai regression này bảo vệ hành vi cất/rút và luồng lab trước đó, không nghiệm thu artwork. Copilot preflight timeout, review về phiên Codex hiện tại; không có kết quả Copilot được xác nhận. Không có SCRIPT ERROR trong lượt chạy cuối; cảnh báo root certificate store thuộc môi trường vẫn còn.

Smoke bổ sung đã bấm nút `Body pose review` thật, kéo phase, bật playback/1x, kiểm tra hướng mirror và quay lại lab. Đã sửa callback nhả focus sau khi chuyển scene để không gọi trên control đã ra khỏi cây scene. Lượt chạy lại không còn lỗi này.

## Checklist hình ảnh còn mở

- [ ] Tỷ lệ đầu–thân–chân và silhouette pose đứng phù hợp nhân vật.
- [ ] Vai, khuỷu, cổ tay và grip nhìn tự nhiên khi cầm đao.
- [ ] Hông–đùi–gối–cổ chân đọc như cơ thể liền, không có seam gây cảm giác ghép rời.
- [ ] Contact/down/passing/up và chuyển động tay–thân có trọng lượng, nhịp hợp lý khi xem ở 0.25x và 1x.
- [ ] Cả hai hướng và nền sáng/tối chấp nhận được trước khi áp dụng sang map.

Vẫn là cutout study: nếp vải tại khớp và bàn tay dùng một ảnh, chưa có corrective frame/biến dạng chuyên biệt. Walk đang tại chỗ, chưa có kiểm tra chân trụ trong tọa độ thế giới hoặc blend khởi hành/dừng/đổi hướng của motor. Không nhân sang run, climb, các vũ khí khác hoặc skill/VFX trong lượt này. Không export Windows. Bản v03 và mesh experiment vẫn giữ trạng thái bị loại; v05 chỉ là bản xem lại.
