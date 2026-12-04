# Dựng map trong Godot

| Scene | Vị trí chỉnh sửa |
| --- | --- |
| [Tutorial](../scenes/levels/tutorial/guided_tutorial.tscn) | `EditTerrain/Lessons`, `Banks`, `Vines`, `Checkpoints`, `Actors` và `Gates`. Scene này chứa cả bản đồ, đối thủ và luồng cốt truyện Tutorial. |
| [Màn 1](../scenes/levels/campaign/stream_trail.tscn) | `EditTerrain` cho tuyến chơi, `StreamScenery` cho cây ven suối, `GroundFlora`, `ForegroundLayer` và `RavineMist`. |
| [Phòng thử di chuyển](../scenes/levels/sandbox/movement_sandbox.tscn) | `LabLayout`, gồm cả dốc và bệ chuyển động trong `Mechanisms`. |
| [Phòng thử boss](../scenes/levels/sandbox/boss_sandbox.tscn) và [phòng thử đối thủ](../scenes/levels/dev/encounter_room.tscn) | Sàn, tường, camera, Player và boss là node trong scene. Phòng đối thủ có thêm `OpponentSpawn`. |
| [Phòng thử trang bị](../scenes/levels/sandbox/equipment_sandbox.tscn) và [phòng thử mesh](../scenes/levels/sandbox/body_mesh_review.tscn) | Các bệ và điểm vào trong `EditTerrain`. Hai scene dùng chung [mẫu địa hình thử](../scenes/levels/sandbox/equipment_terrain.tscn). |

## Chỉnh một đoạn

1. Chọn node trong cây **Scene**, mở tab **2D** và dùng **Move** để di chuyển. Có thể nhập tọa độ trong **Transform → Position**.
2. Dùng **Size** để đổi chiều dài hoặc độ sâu. Dùng **Surface Points** để thêm điểm giữa hai đầu mép trên. Nhập X tính từ mép trái và theo thứ tự tăng dần, Y âm để nâng mặt đất. Cầu và bệ mỏng có mặt phẳng.
3. Với dây leo, kéo marker trong `Vines` và chọn **Exit Bank** nếu dây dẫn tới một vách trèo. Điểm lưu nằm ở `Checkpoints`. Vùng đích Màn 1 có **Area Size**.
4. Chọn `EditTerrain` rồi bấm **Cập nhật xem trước** sau khi đổi bố cục để dựng lại cây, rêu và cảnh phụ dựa theo mặt đất. Các lớp xa hiển thị ở vị trí gốc trong Editor. Nhấn **F6** để xem parallax và hiệu ứng chuyển động trong game.

Nếu dời một đoạn nhiều, kiểm tra cả dây, điểm lưu, lính và vật trang trí được đặt riêng quanh đó. Chạy thử từ điểm lưu trước và sau đoạn đã sửa.

Các bờ đá và bệ trong Tutorial và Màn 1 là **StaticBody2D** có sẵn trong scene. Cùng một node vẽ địa hình trong Editor và khi chơi. Node con **Collision** cập nhật theo **Size** và **Surface Points**. Để đổi hình hoặc chất liệu của bờ đá, chỉnh trực tiếp các thuộc tính của node đó.

## Xem toàn bộ scene

Trong tab **2D**, chọn `EditTerrain/SceneBounds` rồi nhấn **F** để đưa khung map vào giữa màn hình. Kéo lùi zoom để xem cả tuyến. Khung xanh chỉ biên map, còn đường đứt là giới hạn camera khi rơi. Có thể ẩn khung bằng biểu tượng con mắt hoặc tắt **Show Camera Guides** trên `EditTerrain` để ẩn đường đứt.

`Actors`, `Checkpoints`, `Gates` và `Vines` có hình xem trước tại đúng vị trí trong scene. Màn 1 có thêm `Gates/ClueTrigger` ở nơi kích hoạt đoạn thoại bên suối. Có thể kéo mốc này để chuyển vị trí bắt đầu đoạn thoại. Bướm và các cọc tre của Tutorial cũng hiển thị trong Editor.

Cọc mục tiêu của Tutorial nằm ở `EditTerrain/Goals`. Kéo cọc theo trục X để đổi mốc hoàn thành bài hoặc tắt **Show In Game** nếu chỉ muốn ẩn phần hình cọc. Cọc và cờ của Màn 1 nằm ở `StreamScenery/Wayfinding`. Bảng chữ thử nghiệm thuộc `LabLayout/Instructions` và `LabLayout/RouteProps` trong phòng thử di chuyển.

Hình ở mốc nhân vật và cổng là ảnh của trạng thái xem trước. Dùng **F6** để xem HUD, hội thoại, hoạt ảnh và hiệu ứng theo trạng thái thực tế.

## Chỉnh cảnh nền và cây cỏ

- **Viễn cảnh:** mở `DistantScenery/Artwork`. Chọn `Sun`, từng `Ridge` hoặc từng dải mây để đổi vị trí, kích thước và màu. Trên node cha, dùng **Camera Follow** để chỉnh tốc độ parallax và **Sky Top / Sky Horizon** để chỉnh màu trời. `-1` dùng tốc độ mặc định từng lớp, `1` giữ cảnh cố định theo tọa độ map.
- **Trung cảnh:** mở `MidgroundScenery/Artwork` ở Tutorial hoặc `ForestScenery/Artwork` ở Màn 1. Có thể kéo, nhân bản hoặc thay **Texture** của từng cụm cây. Thác xa của Tutorial nằm ở node `Waterfall`. Mây và sương dạng **ColorRect** có **Speed**, **Density** và **Mist Color** trong **Material → Shader Parameters**.
- **Cây và tre:** mở `LandscapeTrim/Plants`. Cây lớn ven suối ở `StreamScenery/Trees`; cây đu của Tutorial ở `TutorialScenery/SwingTrees`. Có thể đổi **Texture**, **Scale**, **Flip H** và **Modulate** cho từng sprite.
- **Bụi cỏ và tiền cảnh:** dùng `Shrubs` và `Saplings` dưới `ForegroundScenery` của Tutorial hoặc `GroundFlora` của Màn 1. Trên node cha, **Plant Spacing** điều chỉnh khoảng cách của cỏ mọc tự động. Tắt **Automatic Ground Cover** nếu muốn đặt toàn bộ cây cỏ bằng tay. Dương xỉ tiền cảnh Màn 1 nằm trong `ForegroundLayer`.

Nếu dời cây đu, kiểm tra cả marker tương ứng trong `EditTerrain/Vines`. Bấm **Cập nhật xem trước** để vẽ lại phần dây và gốc cây, rồi thử tầm bắt dây bằng F6. Các cây và bụi đặt tay giữ nguyên vị trí đã lưu, nên có thể cần dời chúng sau khi chỉnh cao độ mặt đất.

### Chi tiết trong TutorialScenery

- `Rapids` chứa từng đoạn thác. `DestinationGate` và `Longhouse/House` là sprite riêng. Các chân nhà và bóng nằm trong `Longhouse` để có thể dời cả nhà một lần hoặc chỉnh từng chân.
- `RockClusters` chứa từng cụm đá. Mở một cụm để sửa `FrontRock`, `RearRock` và `Shadow` riêng. Dùng **Dimensions** để đổi kích thước đá hoặc bóng và **Moss Texture** để thay cụm rêu trên đá.
- `BambooStakes`, `SwingTrees` và `TreeShadows` chứa từng cọc, cây và bóng gốc. Chọn node trong Scene rồi dùng công cụ Move hoặc nhập **Transform → Position**.
- `Vines` chứa từng dây nhìn thấy trong cảnh. **Branch UV** đặt vị trí dây quấn trên ảnh cây. Để đổi chỗ Đăm Săn bắt dây, dời marker tương ứng trong `EditTerrain/Vines`. Dây nhìn thấy sẽ cập nhật theo marker.

### Thác và đá đặt tay

- `Waterfall` là một sprite ở gốc scene Tutorial và dùng tọa độ cố định theo map. Chỉnh **Transform → Position** và **Scale** trên sprite trong `guided_tutorial.tscn`. Các giá trị này được kế thừa khi bắt đầu từ sảnh. Trong **Material → Shader Parameters**, chỉnh chuyển động và sương của thác.
- F6 và nút bắt đầu ở sảnh cùng mở `guided_tutorial.tscn`. Khi tiếp tục bản lưu đang ở Màn 1, sảnh mở thẳng `stream_trail.tscn`.
- Kéo [Flowing Waterfall](../scenes/levels/props/flowing_waterfall.tscn) vào map để đặt thêm thác trang trí. Gốc node nằm gần chân thác. Chỉnh **Scale**, **Flow Speed**, **Turbulence**, **Spray Enabled** và **Spray Opacity** trên node gốc. Khi cần dời riêng bụi nước, mở scene mẫu hoặc bật **Editable Children** cho instance rồi kéo node `Spray`.
- Kéo [Mossy Stepping Slab](../scenes/levels/props/mossy_stepping_slab.tscn) từ **FileSystem** vào scene để tạo điểm đáp giữa suối. Mốc gốc của node nằm ngang với mặt đá. Chỉnh **Dimensions** để cập nhật cả hình và va chạm, rồi thử khoảng cách giữa các phiến bằng F6.
- Phiến đá đặt sẵn trong Tutorial nằm ở `EditTerrain/Props/MossySteppingSlab`.
- Kéo [Mossy Boulder](../scenes/levels/props/mossy_boulder.tscn) hoặc [Mossy Split Boulder](../scenes/levels/props/mossy_split_boulder.tscn) vào scene để đặt đá trang trí. Tắt hoặc bật **Solid** trong Inspector để kiểm soát va chạm. Dùng **Detail Seed**, **Stone Tint** và **Moss Tint** để thay cách rêu bám và đổi tông từng tảng.

Sprite thác v2 được tạo bằng ImageGen tích hợp từ concept khe suối và sprite thác trước đó. Yêu cầu tạo ảnh tập trung vào vách bazan nâu xám nhiều bậc, nước xanh lam lục chảy thành nhiều nhánh, bọt mỏng ở chỗ tiếp nước, rêu xanh sẫm, hồ nông và sương nhẹ trên nền trong suốt.

## Tạo map mới

Dùng [Map Layout](../scenes/levels/templates/map_layout.tscn) làm scene bố cục riêng cho map. Lưu bản sao, đặt dưới node gốc của màn với tên `EditTerrain`, rồi chỉnh các node ví dụ. Dùng `Layout Settings` cho biên map. Giữ tối thiểu ba lớp, ưu tiên viễn cảnh, trung cảnh, địa hình chơi và tiền cảnh. Đặt sương, khói và ánh sáng ở nhóm hiệu ứng.

Script của màn dùng `_read_editable_traversal()` trước khi dựng địa hình. Các vị trí đối thủ, cổng tiến độ và điều kiện hoàn thành được nối với logic của từng màn qua marker. Sau khi nối luồng vào và ra, chạy thử đường chính, rơi xuống vực, bám dây và hồi sinh từ checkpoint.
