# Thiết kế nhân vật và khả năng vượt địa hình

Baseline prototype ngày 2026-12-01. Đây là profile thử nghiệm đã chạy, chưa chốt thiết kế nhân vật canon hoặc độ khó màn chính.

## Điều khiển và quy tắc

| Input | Hành động |
|---|---|
| Space khi đứng đất / còn coyote | Nhảy chính |
| Nhả rồi nhấn Space khi trên không | Một lần nhảy thêm; không có lần thứ ba |
| Giữ C gần mặt đứng có dây leo/vạch bám | Bám tường, ngừng rơi |
| Giữ C + W/Up hoặc S/Down | Leo lên hoặc xuống tường |
| Space khi đang bám tường | Bật khỏi tường theo hướng ngược mặt tường |
| Giữ C khi tay vào vùng mép | Bám mép |
| W/Up hoặc Space trong lúc giữ C ở mép | Kéo người lên nếu có đủ chỗ |
| Nhả C ở tường/mép; hoặc S ở mép | Buông xuống; cần nhả C rồi giữ lại để bám mới |

Nhảy đôi được hồi khi tiếp đất hoặc hoàn tất trèo mép, không hồi chỉ vì bám tường. Bật tường không cấp lại air jump. Walk-off vẫn có một air jump nếu profile cho phép. Giữ Space không tự nhảy thêm; jump cut tiếp tục hoạt động khi nhả sớm.

Đang bám/leo/trèo thì không bắt đầu attack, parry hoặc dash. Hurt, death, pause và respawn hủy traversal. Mantle là hành động physics dài 400ms: đã bắt đầu thì hoàn tất dù nhả C; va chạm mới, hurt hoặc pause vẫn có thể ngắt. Không có i-frame do traversal. Chưa dùng stamina hoặc giới hạn thời gian bám trong profile này.

## Kích thước và pivot

| Thành phần | Contract hiện tại |
|---|---|
| Actor | CharacterBody2D, scale (1, 1), tọa độ root tại chân |
| Body collider | RectangleShape2D 32×64, local center (0, -32) |
| Hurtbox | Collider theo scene player, độc lập animation |
| Sprite frame | SVG 64×80, sprite center tại (0, -40) |
| Vùng đứng thấy được | Khoảng 32×64 ở giữa frame; mép trong suốt dành cho tay/cape |
| Điểm tay bám | 52px trên chân, tuning bằng MovementConfig |
| Animation flip | Flip sprite theo hướng; không flip hoặc scale collider |

`TraversalMotor.body_clear()` đọc collider thực tế để thử chỗ đứng. Khoảng cách ngang khi treo và đặt chân dùng nửa bề rộng collider. Các probe và hand height vẫn cần đối chiếu lại nếu thay tỷ lệ nhân vật. Motor hiện hỗ trợ rig RectangleShape2D này; đổi sang Capsule/custom shape cần cập nhật phần đọc kích thước, không chỉ thay art.

Không tự kéo giãn sprite để “vừa” terrain hoặc đổi collider theo từng frame. Khi thay art phải giữ root ở chân, tay bám gần điểm neo, và đảm bảo silhouette/weapon/hurtbox giải thích đúng gameplay. Vũ khí/attack art hiện vẫn là prototype; chưa nghiệm thu khớp tầm vũ khí sản xuất với hitbox.

## Tuning

Thông số định nghĩa trong `scripts/resources/movement_config.gd`, profile gắn tại `data/player/default_movement.tres`:

| Tham số | Baseline |
|---|---|
| extra_jumps | 1; đặt 0 để thử profile nhảy đơn |
| air_jump_velocity | -570px/s |
| climb_speed | 120px/s |
| wall_probe_distance | 30px tính từ root theo hướng nhìn |
| hang_hand_height | 52px |
| mantle_seconds | 0.4s |
| regrab_seconds | 0.2s sau khi buông/bật tường |
| wall_jump_push / velocity | 300px/s ngang, -590px/s dọc |
| wall_jump_lock_seconds | 0.12s giữ lực bật trước khi locomotion tiếp quản |

Double jump và climbing đang bật sẵn trong prototype, kể cả boss tutorial. Chưa có hệ thống mở khóa theo chương hoặc save progression. Không giả định nhân vật trong bản sản xuất sẽ có toàn bộ kỹ năng từ đầu.

## Số đo thực tế để thiết kế màn

Đo bằng `tests/traversal_metrics.gd`, Godot 4.7.2, physics 60 Hz, nền phẳng rộng, chạy đủ tốc độ trước khi nhảy, giữ jump qua apex; nhảy thêm sau apex lần đầu:

| Profile | Độ cao chân tối đa | Quãng ngang tới tiếp đất cùng cao độ |
|---|---|---|
| Nhảy đơn | 112.1px | 186.4px |
| Nhảy đôi | 206.2px | 312.0px |

Đây là phép đo script theo một input cụ thể, không là cam kết người chơi luôn đạt. Gia tốc, jump cut, thời điểm nhảy lần hai và chênh cao đích làm đổi kết quả. Không ghép cực đại độ cao và cực đại tầm ngang thành cùng một yêu cầu nhảy.

Khuyến nghị blockout ban đầu: bậc bắt buộc nhảy đơn khoảng 64px, khe ngang khoảng 96–128px; thử nhảy đôi bằng bậc 128–144px hoặc khe 192–208px trước khi tăng. Đây là các budget riêng, chưa chứng minh mọi tổ hợp cùng khả thi. Giữ biên an toàn và xác minh từng đoạn bằng controller thật. Hand catch có thêm tầm với nhưng chỉ hợp lệ khi đứng/treo/trèo không bị collider cản.

## Thay nhân vật hoặc tuning

- [ ] Chốt collider/pivot/hand marker trước khi sản xuất hàng loạt sprite.
- [ ] Đối chiếu đầu, chân, tay, cape và vũ khí trong tất cả clip; không để hiệu ứng ngụ ý tầm đánh sai.
- [ ] Chạy lại metrics sau khi đổi gravity, run speed, jump, dash hoặc kích thước.
- [ ] Chạy lại profile nhảy đơn và profile traversal; giữ test chống lần nhảy thứ ba.
- [ ] Thử tường hai hướng, mép thiếu headroom, vật cản xuất hiện giữa mantle, pause/hurt/respawn.
- [ ] Kiểm tra boss/encounter để đánh giá kỹ năng mới có tạo đường bỏ qua cơ chế hay không, khi đủ điều kiện nghiệm thu.

Tài liệu liên quan: [địa hình](terrain-and-levels.md), [animation/VFX](animation-vfx-contract.md), [bằng chứng QA](../advanced-traversal-qa.md).
