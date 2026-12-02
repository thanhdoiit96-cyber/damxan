# Đăm Săn

Game hành động 2D trong Godot. Hướng mỹ thuật đã chốt là **Pixel-art HD**, với animation nhân vật vẽ theo từng khung sprite. [Đặc tả mỹ thuật và animation](docs/pixel-art-hd.md)

## Chạy prototype

Mở `project.godot` bằng Godot 4.7 và nhấn **F5** để chạy [tutorial Đăm Săn](scenes/levels/tutorial/guided_tutorial.tscn). Tutorial dẫn qua di chuyển, combo, nhảy đôi, parry, đu qua Grove và boss. Nhấn **L** để vào phòng thử cơ chế, hoặc **P** để mở cài đặt.

- [Cảnh và tài nguyên nhân vật](scenes/player/player.tscn)
- [Bộ SpriteFrames hiện dùng trong prototype](data/player/player_frames.tres)
- Nhấn **A/D** hoặc **←/→** để đi. Giữ cùng một hướng khoảng **1,75 giây** trên mặt đất để chuyển sang chạy.
- Tới gần vòng đu để tự cất dao và khiên. Nhảy rồi giữ **C** để bám, dùng **A/D** lấy đà và nhấn **Space** để phóng sang bờ. Trang bị tự rút khi tiếp đất.
- Ở vòng xanh sát vách, giữ **C** và đu về phía mép xanh để tự bám mép. Có thể thả **C**, nhấn **Space** để trèo hoặc **S** để buông.
- **J** đánh, bấm lại khi hiện gợi ý để nối tối đa 3 đòn. Bộ đếm combo tăng khi đòn trúng. Bấm **K** đúng nhịp để parry hoặc giữ **K** để đỡ đòn trước mặt.
- [Quy trình kiểm thử](docs/testing-agent-workflow.md)
