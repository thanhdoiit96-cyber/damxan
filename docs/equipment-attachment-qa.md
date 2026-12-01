# Equipment attachment lab — technical prototype

Cập nhật body: lab hiện dùng [painted cutout rig Trail 01](trail-body-rig-qa.md) với idle/slow walk/walk/run; vũ khí vẫn là geometry kiểm tra. Mô tả renderer primitive và kết quả Windows bên dưới là bằng chứng của lượt trước. Lượt mới **không export Windows**, theo yêu cầu người dùng.

Mở **P → Equipment attachment lab (prototype)** trong tutorial/laboratory/boss. Hoặc mở `scenes/levels/sandbox/equipment_sandbox.tscn` và chạy F6 trong Godot. Chọn dao, spear, crossbow, shield hoặc dao_shield; Stow/Draw thử thủ công, Retry về đầu lab, Tutorial quay lại course đã lưu.

Giữ phím bám sớm để hoàn tất cất trang bị, rồi dùng phím leo. Khi lên sàn sau mantle hoặc buông bám và tiếp đất, trang bị được rút về ready; giữ liên tục phím bám sau mantle không tạo vòng lặp cất/rút. Cửa sổ Settings vẫn có đổi phím như trước.

## Đã triển khai trong lab

- EquipmentTransition opt-in: READY → STOWING → SECURED → DRAWING → READY, thời gian thử 0.4 giây mỗi chuyển tiếp, không phải timing thiết kế cuối.
- Một representation mỗi item đi liên tục giữa vị trí tay và chỗ mang. Profile hai tay, khiên và đao–khiên có vị trí tay riêng; hai item không dùng chung một tay.
- Traversal chỉ được phép khi SECURED. Nhân vật vẫn chịu gravity và collision trong lúc cất; không thêm i-frame, dịch chuyển hoặc treo người trên không.
- Giữ trang bị cất qua wall grip/climb/hang/mantle. Rơi/buông bất ngờ giữ trạng thái cất cho đến khi có sàn an toàn rồi mới rút.
- Yêu cầu cất mới khi đang rút đảo tiến trình liên tục; hurt tạm dừng chuyển tiếp, death dừng, pause giữ tiến trình, retry về trạng thái an toàn với profile đang chọn.
- Đổi profile lúc đang cất không thay item đang nhìn thấy ngay; profile được chọn mới dùng khi trở lại draw/ready.
- Dùng chung failure/recovery menu; vào lab không xóa tutorial snapshot. Quay lại được các khu đã mở.
- Player scene thông thường không có Equipment node nên giữ gameplay hiện có; hook chỉ hoạt động khi lab gắn component.

## Phạm vi chưa hoàn tất

**Renderer là hình khối kỹ thuật, không phải art vẽ tay hoặc animation production từ model sheet.** Nó kiểm tra state/socket/nhịp cất–rút; chưa phải hoàn thiện động tác nhân vật.

- Chưa có kho/inventory, lưu loadout hoặc chuyển vật lý giữa các vũ khí đang cất; nút đổi profile là công cụ preview và có thể thay mẫu hiển thị khi ở trạng thái stored.
- Chưa có grip/bao/dây/giá đeo authored theo từng mẫu vũ khí; đường chuyển socket là tuyến tính và chưa collision-aware cho toàn thân vũ khí. Giáo dài, khiên và trần thấp cần xử lý thêm bằng art/geometry thật.
- Chưa có catch một tay để cất tức thì khi bất ngờ chạm mép. Cần giữ phím bám đủ sớm trong lab; không hứa mọi pha bắt mép muộn đều hoạt động.
- Chưa có motor đu, walk/slow_walk/roll riêng hoặc bốn bộ chiến đấu. Combat trong lab được tắt để tránh nỏ/giáo sử dụng đòn melee placeholder và gây hiểu nhầm.
- Chưa thiết kế skill/VFX riêng, đúng gate sau duyệt demo. Đây chưa phải demo nhân vật hoàn chỉnh đã được duyệt.

## Verification

- `equipment_transition_regression.gd`: **43 PASS**, năm profile, đường cất/rút, số item, pause/hurt/death/retry, reverse liên tục, leo/hang/mantle thật, khôi phục sau mantle, đổi profile và recovery.
- `equipment_navigation.gd`: **4 PASS**, vào lab từ Settings, giữ course, chết mở recovery và quay lại lesson đã mở.
- Movement 17, advanced traversal 37, combat 19, combo/AI 27, presentation 29, keybindings 22, recovery 37, tutorial 36, guidance 16: **240 PASS**. Tổng lượt này **287 assertions Godot PASS**.
- Test pipeline thực chạy các suite liên quan; preflight Copilot không xác nhận entitlement khả dụng (snapshot 0), không gửi prompt AI và chuyển sang review của Codex hiện tại.
- [Ảnh technical lab](evidence/equipment-attachments.png) chụp khi giáo đang cất và nhân vật đang leo; không dùng làm bằng chứng art đã hoàn thiện.
- Windows build lại; QA export kiểm tra resource lab, cất và retry cùng các smoke hiện có. ZIP được cập nhật. Không chạy full export playthrough/profiling.
- Môi trường vẫn báo root certificate store và editor settings ngoài workspace; runtime cuối không có lỗi script.

## Bước kế tiếp

Áp profile/socket này vào source body đã chuẩn hóa, dựng các vòng locomotion và chuyển tiếp tay/trang bị thật. Thử một mẫu đao trước, rồi mở rộng giáo/nỏ/khiên; chỉ mở chiến đấu cơ bản khi pose/state tương ứng được nối đúng. Không chuyển sang skill/VFX trước duyệt demo.
