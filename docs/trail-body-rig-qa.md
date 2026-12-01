# Trail 01 painted body rig — first animation pass

Cập nhật mới nhất: người dùng duyệt riêng trạng thái cất/rút khi leo và yêu cầu chỉnh body/kích thước. Đã có [bản căn tỷ lệ v02 + camera gần](trail-body-proportions-qa.md), mapping runtime hiện là `body-source-v02.tres`. Các số liệu first pass bên dưới giữ làm lịch sử của lượt trước.

Mở **P → Equipment attachment lab** hoặc chạy scene `scenes/levels/sandbox/equipment_sandbox.tscn` bằng F6. Chọn **slow walk / walk / run**, rồi dùng phím di chuyển. Khi đứng yên nhân vật dùng vòng idle thở nhẹ. Có thể chọn các profile trang bị và thử cất–leo/trèo–rút như trước.

**Không xuất hoặc đóng gói Windows trong lượt này theo yêu cầu người dùng.** Bản ZIP cũ không chứa body mới; xem bản thay đổi trong project Godot. Về sau chỉ export Windows khi người dùng yêu cầu rõ ràng.

## Đã làm

- Tạo source raster có alpha gồm 16 phần đầu, thân, eo/vạt, tay/bàn tay, chân/bàn chân, dựa trên model Trail 01. Một source đầu/trang phục được dùng lại xuyên các vòng, tránh thay mặt/quần áo ở từng frame tạo sinh.
- Resource `body-source-v01.tres` ánh xạ region và texture; `TrailBodySource`/`trail_body_rig.gd` ghép các phần bằng rig pose 2D. Không cắt hoặc sửa bitmap bằng Python: chỉ đọc alpha để ghi vùng UV, PNG gốc giữ nguyên.
- Vòng idle, đi chậm, đi, chạy là **cutout procedural first pass**, không phải các sprite sheet frame-by-frame đã retouch. Body offset được nội suy, gait phase theo quãng đường đi thực.
- Ba speed profile **70 / 140 / 260 logical px/s** chỉ trong lab. Mỗi profile có stride/lift riêng; chân trụ được giữ theo vị trí thế giới trên mặt phẳng, chân bước có pha nâng/đưa tới.
- Tay đọc cùng điểm nắm với item; giáo/nỏ có tay đỡ, khiên và đao–khiên có tay riêng. Khi cất/rút, tay theo đường socket; khi bám/treo mép, dùng điểm tiếp xúc hoặc edge của traversal.
- Giữ actor scale `(1,1)`, body collider 32×64 và motor/nguồn damage hiện tại. Gait config được duplicate riêng, không làm đổi Resource của player thường.
- Camera lab và lớp terrain cho xem rõ chân/body; model mới chỉ bật trong lab, main tutorial giữ bộ art cũ.

## Giới hạn cần biết

- Đây là bản animation đầu để xem chuyển động/đồng bộ, **chưa duyệt demo** hoặc chất lượng animation cuối.
- Cần retouch seam, tỷ lệ chi tiết, nếp vải, tư thế ngón tay và chuyển tiếp bắt đầu/dừng/đổi hướng. Không tuyên bố không trượt chân trên mọi slope/platform hoặc lúc touchdown chỉ từ test chân trụ trên sàn phẳng.
- Jump/climb/mantle đang dùng fallback pose/anchor để giữ lab chạy được; chưa phải các clip vẽ tay hoàn chỉnh theo key-pose board. Roll, motor đu và bốn bộ combat vẫn chưa có trong lab.
- Vũ khí vẫn là geometry chẩn đoán; chưa phải đao/giáo/nỏ/khiên final. Socket/bounds/bao/dây và cất/rút từng mẫu còn cần authored riêng.
- Chưa có PSD/layer file vẽ tay chỉnh thủ công; source hiện tại là PNG modular có alpha và resource UV. Thay source phải rà lại region/anchor.
- Chưa thiết kế skill hoặc VFX đặc trưng, giữ gate sau duyệt demo. Full export/profiling và nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED.

## Verification

- `trail_body_rig_regression.gd`: **25 PASS** — 16 source parts, collider, idle, UI chọn gait, ba tốc độ/vòng, chân trụ world-space, pause, dừng, năm grip profile, facing và reset/resource isolation.
- Equipment transition 43, navigation 4, movement 17, advanced traversal 37, keybindings 22, presentation 29, recovery 37: **189 PASS**. Tổng lượt này **214 assertions Godot PASS**.
- 16 test Python của pipeline PASS. Copilot preflight không xác nhận được quota khả dụng (snapshot 0 hoặc timeout ở các lần kiểm tra); review fallback do Codex thực hiện, không gửi prompt AI Copilot.
- [Ảnh từ scene chạy thật](evidence/trail-body-rig.png). Ảnh là một frame của rig, không thay bằng chứng các vòng chuyển động trong scene.
- Đã kiểm tra PNG alpha, region/resource references, nguồn/prompt và trạng thái kế hoạch. Các lỗi typed-array ở bản đầu đã sửa; runtime cuối không có lỗi script. Môi trường vẫn có cảnh báo root certificate store/editor settings ngoài workspace.

## Bước tiếp theo

Rà chuyển động đầu–cuối vòng và đổi hướng, cải thiện seam/shape; sau đó author jump/land/roll và climb/mantle thay cho fallback. Mở rộng động tác chiến đấu cơ bản bốn vũ khí theo contract sau locomotion. Skill/VFX riêng chỉ bắt đầu sau duyệt demo.
