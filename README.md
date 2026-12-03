# Đăm Săn

Game hành động 2D trong Godot. Hướng mỹ thuật đã chốt là **Pixel-art HD**, với animation nhân vật vẽ theo từng khung sprite. [Đặc tả mỹ thuật và animation](docs/pixel-art-hd.md)

## Chạy prototype

Mở `project.godot` bằng Godot 4.7 và nhấn **F5** để mở [sảnh Đăm Săn](scenes/ui/main_hub.tscn). Chọn **Chơi mới** để bắt đầu từ nhà dài hoặc **Tiếp tục** để mở điểm lưu tự động. Game có một ô lưu và sẽ hỏi xác nhận khi chơi mới thay thế tiến độ hiện tại. Tutorial dẫn qua di chuyển, combo, nhảy đôi, parry, đu qua Grove và boss. Nhấn **P** để mở cài đặt hoặc **Esc** để tạm dừng và về sảnh.

- [Cảnh và tài nguyên nhân vật](scenes/player/player.tscn)
- [Bộ SpriteFrames hiện dùng trong prototype](data/player/player_frames.tres)
- Nhấn **A/D** hoặc **←/→** để đi. Giữ cùng một hướng khoảng **1,75 giây** trên mặt đất để chuyển sang chạy.
- Tới gần dây leo để tự cất dao và khiên. Nhảy rồi giữ **C** để bám, dùng **A/D** lấy đà và nhấn **Space** để phóng sang bờ. Trang bị tự rút khi tiếp đất.
- Ở dây leo sát vách, giữ **C** và đu về phía mỏm đá phủ rêu để tự bám mép. Có thể thả **C**, nhấn **Space** để trèo hoặc **S** để buông.
- **J** đánh, bấm lại khi hiện gợi ý để nối tối đa 3 đòn. Bộ đếm combo tăng khi đòn trúng. Bấm **K** đúng nhịp để parry hoặc giữ **K** để đỡ đòn trước mặt.
- [Quy trình kiểm thử](docs/testing-agent-workflow.md)

### Địa hình tutorial

Tuyến đi từ chòi đầu đường qua các bệ tre và khe nhảy, sân tập có cọc tre chỉ đường, rừng có điểm đu và vách bám, rồi đến sân trùm dưới cổng đá. Trong Inspector của `GuidedTutorial`, chỉnh **Trail Platforms** để đổi nền và bệ trước khu rừng. Tài nguyên [Tutorial Swing Grove](data/levels/tutorial_swing_grove.tres) chứa nền đá, vòng đu và mép bám. Các điểm lưu theo từng bài nằm trong [Tutorial Flow](data/tutorial/grove_tutorial.tres).

### Phòng thử đối thủ

Trong Godot Editor, nhấn **F5 → Phòng thử đối thủ** hoặc mở [scene phòng thử](scenes/levels/dev/encounter_room.tscn) và nhấn **F6**. Chọn lính, thú, quái hoặc boss từ danh sách. Bảng bên phải hiện trạng thái AI, sinh lực và pha của boss. **R** thử lại đối thủ đang chọn. Phòng dùng trạng thái riêng và được loại khỏi gói xuất bản.
