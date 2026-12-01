# Tutorial guidance — 2026-12-01

Tutorial có card mục tiêu gọn thay dải HUD debug toàn chiều ngang. Checklist đọc proof và điều kiện thật: mantle tách khỏi đến lối ra; Guard và Brute có mục riêng; boss chỉ bắt đầu khi người chơi chủ động. Đích reach_x có cờ GOAL trang trí. Hướng dẫn theo tình huống, notice checkpoint và thanh HP boss cùng card được nối với Settings/đổi phím.

Thiết kế và phạm vi: [brief màn đại diện](design/representative-screen-brief.md). Script presentation: `scripts/ui/tutorial_guidance.gd`; marker: `scripts/levels/trail_goal_marker.gd`. Label HUD cũ vẫn tồn tại để giữ tương thích, nhưng ẩn ở tutorial. Laboratory giữ HUD thử nghiệm.

## Verification

- 16 kiểm tra mới PASS: marker khớp đích và không collision, proof mantle không tự hoàn thành exit, theo dõi hai đối thủ độc lập, context bám/treo mép, notice checkpoint/pause, boss chờ bắt đầu, phím tùy chỉnh, bố cục 150%, thanh boss không đè card, chết ẩn hướng dẫn và không tự advance.
- Tutorial 36, recovery 37, keybindings 22, progress save 21 và navigation 8 PASS. Tổng lượt này 140 regression PASS.
- [Ảnh Grove ở cỡ chữ 150%](evidence/tutorial-guidance.png), render fixture không ghi save tiến trình thật.
- Windows được build lại và chạy smoke checkpoint/save/recovery/input/settings hiện có. Không chạy profiling hoặc vòng full tutorial export ở bước này.
- Môi trường còn báo root certificate store và editor settings ngoài workspace; runtime cuối không có lỗi script.

M4 vẫn IN_PROGRESS. Toàn bộ hình ảnh và giao diện mới là phác thảo chưa duyệt; nghiệm thu cảm giác chơi/độ khó và full export/profiling giữ DEFERRED.
