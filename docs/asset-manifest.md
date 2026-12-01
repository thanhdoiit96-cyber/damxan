# Asset provenance — prototype

Reference studies mới: [nhân vật/trang bị](art-direction/reference-studies/character-equipment-v01.png), [nhà dài/props](art-direction/reference-studies/longhouse-props-v01.png), tạo bằng image_gen tích hợp từ 7 ảnh người dùng. Trạng thái CONCEPT_ONLY, chưa đưa vào game. [Nguồn, prompt và giới hạn](art-direction/reference-studies/provenance.md); ảnh gốc giữ nguyên trong `imageToCompare`, được loại khỏi cả hai export preset.

Art direction: [comparison board v01](art-direction/style-comparison-v01.png), tạo bằng image_gen tích hợp, không dùng ảnh input bên ngoài. Người dùng đã chọn hướng A vẽ tay cách điệu cho P0; hình nhân vật/đối tượng trên board vẫn CONCEPT_ONLY, chưa phải sprite hoặc thiết kế chính thức. Prompt và giới hạn tại [concept provenance](art-direction/concept-provenance.md).

| Nhóm | Nguồn / cách tạo | Tệp / owner | Ghi chú |
|---|---|---|---|
| Player SVG frames | Tạo mới bằng hình học vector trong dự án, không đầu vào ảnh bên ngoài | `tools/generate_player_sprites.py` → `assets/sprites/player/*.svg` | 46 frame, 16 clip; rig phi canon, chưa là trang phục/nhân vật được duyệt |
| SpriteFrames | Resource trỏ tới các SVG trên | `data/player/player_frames.tres` | Sinh cùng generator, không sửa riêng rồi sinh đè nếu chưa đưa thay đổi vào generator |
| Terrain / moss / vines | Vẽ bằng primitive Godot tự tạo | `scripts/levels/terrain_piece.gd` | Art bề mặt khớp Rect2 collider, dấu bám theo group |
| Forest / hills / sky | Vẽ bằng primitive Godot tự tạo | `scripts/levels/forest_backdrop.gd` | Các lớp background không collision |
| Traversal VFX | Primitive Godot tự tạo | `scripts/vfx/traversal_burst.gd` | Không dùng texture/particle bên thứ ba |
| Combat impact / tones | Primitive/PCM sine tự tạo trong dự án | `scripts/ui/impact_marker.gd`, `combat_presentation.gd`, `scripts/levels/boss_sandbox.gd` | Không gán bối cảnh nhạc cụ văn hóa |
| Godot icon | Tệp có sẵn từ scaffold trước task | `icon.svg` | Giữ nguyên; không dùng làm character/level art |

Không có asset game tham chiếu hoặc gói bên thứ ba được tải trong phần triển khai này. Khi thay asset phải cập nhật provenance và điều kiện sử dụng đi kèm; manifest này không cấp lại license cho nguồn bên ngoài.
