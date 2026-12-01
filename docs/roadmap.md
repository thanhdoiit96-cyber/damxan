# Roadmap / dependency gates

**Điều chỉnh ưu tiên mới nhất:** hoãn vòng playthrough toàn tuyến/profiling export (`DEFERRED`), quay lại theo [checklist](deferred-export-checklist.md) khi có vertical slice đại diện hoặc trước mốc demo bên ngoài. Vẫn chạy smoke/regression liên quan từng thay đổi. Đã thêm đổi phím trong P → Keyboard controls, lưu/reset cấu hình và hướng dẫn động; xem [keyboard QA](keybindings-qa.md). Ưu tiên tiếp tục màn đại diện/yêu cầu thiết kế. Các đề xuất profiling ở lịch sử bên dưới không còn là bước bắt buộc ngay lúc này.

Đã có ZIP Windows x86_64 chạy độc lập, preset player/QA, build/verify/package scripts và kiểm tra save qua hai tiến trình export, recovery, di chuyển/nhảy đôi, render OpenGL. Phạm vi và giới hạn tại [Windows export QA](windows-export-qa.md). Bước tiếp theo: profiling và playthrough toàn tuyến trong bản export; chưa đánh dấu M4/M5 hoàn thành. Trạng thái thiết kế PHÁC THẢO / CHƯA DUYỆT và nghiệm thu cảm giác chơi/độ khó DEFERRED giữ nguyên.

Progress save v1 đã triển khai: tự lưu/khôi phục tutorial, checkpoint và unlock qua lần đóng ứng dụng; schema/ID validation, file dự phòng và xử lý lỗi ghi. Xem [progress save QA](progress-save-qa.md) cho bằng chứng mới nhất và phạm vi. Đề xuất tiếp theo: bản export Windows và kiểm tra luồng/save trong bản đóng gói. M4 vẫn IN_PROGRESS; thiết kế vẫn PHÁC THẢO / CHƯA DUYỆT và nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED.

Props nhận diện tuyến/checkpoint/arena đã có trong tutorial và laboratory, trạng thái **PHÁC THẢO / CHƯA DUYỆT** như toàn bộ hình ảnh hiện tại. 138 regression PASS trong lượt kiểm tra props và hai playthrough PASS; xem [route props QA](route-props-qa.md). M4 vẫn IN_PROGRESS. Hạng mục đề xuất tiếp theo: lưu/khôi phục tiến trình qua lần đóng game; nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED.

Cập nhật M4: Guard/Brute/boss tutorial đã có vector puppet và animation đọc từ state gameplay. 169 kiểm tra liên quan PASS, tutorial input-only PASS; xem [opponent presentation QA](opponent-presentation-qa.md). M4 vẫn IN_PROGRESS; hạng mục tiếp theo là props nhận diện đường đi/checkpoint/arena. Nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED.

## Quyết định nghiệm thu ngày 2026-12-01

Theo yêu cầu người dùng, **hoãn nghiệm thu cảm giác chơi và độ khó** đến khi có màn chơi, nhân vật, animation và hiệu ứng cụ thể. Trạng thái riêng của phần nghiệm thu này là `DEFERRED`, không phải PASS/FAIL. Không yêu cầu người dùng đánh giá lại mô hình placeholder để tiếp tục công việc.

Tiếp tục M4 về art/animation/VFX/audio/HUD và xây màn đại diện phù hợp phạm vi; vẫn duy trì kiểm thử logic, regression và xử lý lỗi chặn chơi. Không tự đánh dấu M1–M3 PASS toàn bộ hoặc bỏ qua dependency kỹ thuật/canon. Điều kiện mở lại và checklist: [playtest-acceptance-checklist.md](playtest-acceptance-checklist.md).

M4 hiện IN_PROGRESS: đã có menu preference, HUD HP/cooldown và feedback hit/parry/hurt dùng chung; 145 regression PASS, có ảnh render kiểm tra. Art/animation và màn đại diện chưa hoàn tất. Bằng chứng và giới hạn: [presentation-qa.md](presentation-qa.md). Không mở lại nghiệm thu cảm giác chơi/độ khó chỉ vì đã có menu/feedback.

Phản hồi mô hình mới nhất: cảm giác chơi còn cơ bản; cột chặn tuyến đã sửa và có test xuyên tuyến; boss hiện tại được xác định là **boss tutorial**, không đại diện độ khó boss màn chính. Sau sửa: 150 regression PASS. Theo dõi FEEL-01, LEVEL-01 và BOSS-01 tại [playtest-feedback.md](playtest-feedback.md). Ưu tiên màn tutorial đại diện và chất lượng combat/presentation trước khi thiết kế boss màn chính riêng.

Mở rộng traversal theo yêu cầu: double jump, grip/climb, hang/mantle, 16 clip vector và Grove nhiều lớp có checkpoint đã triển khai; 187 regression PASS và input-only traversal PASS. Geometry/tuning đã có Resource và bộ tài liệu thiết kế nhân vật–địa hình–animation. Xem [advanced-traversal-qa.md](advanced-traversal-qa.md). M4 vẫn IN_PROGRESS: đây là prototype có art đại diện hơn, chưa mở nghiệm thu trải nghiệm toàn game hoặc các chương canon.

Đã nối thành tutorial bảy bài làm main scene F5, có gate/mục tiêu/checkpoint/retry và boss chờ E ở đoạn cuối; laboratory mở bằng L. 231 regression PASS, full tutorial input-only PASS (3291 tick, 0 death). Xem [tutorial-qa.md](tutorial-qa.md) và [thiết kế tuyến](design/guided-tutorial.md). Tiến trình course chưa lưu đĩa; art quái/boss, save/export/profiling và vertical slice 10–15 phút vẫn chưa hoàn tất. Ưu tiên tiếp theo của M4: animation/presentation đối thủ và props màn. Nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED.

| ID | Scope | Owner skills | Depends | Gate |
|---|---|---|---|---|
| M0 | Repo audit, canon import, engine decision | director, narrative, architecture | none | ADR, canon register |
| M1 | Greybox movement + camera | controller, camera, level | M0 engine | sandbox jump/dash/respawn |
| M2 | Combat + 2 enemies | combat, enemy, animation | M1 | damage/cancel/AI tests |
| M3 | Boss sandbox 2 phases | boss, combat, level | M2 | phase/retry tests |
| M4 | Art/VFX/audio/HUD pass | art, animation, vfx, audio, UI | M2–3 | readability/accessibility |
| M5 | Vertical slice 10–15 min | director, level, save, QA | M3–4, canon for story | playthrough, save, profiling |
| M6 | Chapters 1–8 production | all | M5 + canon approved | per chapter gate |
| M7 | Release candidate | performance, QA, release | M6 | export + regression |
Không làm tám chương đồng thời trước khi core loop được duyệt. M0 thiếu canon vẫn cho phép M1–M4 sandbox không cốt truyện. Mỗi milestone ghi evidence và trạng thái NOT_STARTED/IN_PROGRESS/BLOCKED/PASS.


Latest recovery behavior and verification: [recovery QA](recovery-qa.md). Session snapshots survive scene changes; disk progress saving is not implemented.
