# Roadmap / dependency gates

Lượt rà hiện tại: [đầu, bàn tay và vai v07](trail-head-hand-shoulder-v07.md). Đã tăng nhẹ đầu/tay, chuyển torso sang ảnh sạch không có vai/cánh tay cũ, căn vai và giới hạn tầm tay. Giữ gate PENDING_USER_REVIEW trong scene pose study; chưa nhân thêm animation hoặc tích hợp motor.

Ưu tiên hiện tại: [tỷ lệ và bàn chân v06](trail-proportion-foot-review-v06.md) sau phản hồi dáng v05 tạm ổn nhưng đầu/chân chưa cân đối. Đã chỉnh đầu, chân, kích thước sandal và chu kỳ chạm gót–tỳ đế–nâng gót. Vẫn giữ gate hình ảnh PENDING_USER_REVIEW; chưa tích hợp motor hoặc nhân thêm animation.

Đã hoàn tất bước dựng lại source theo lớp và pilot pose/walk để rà hình: [v05](trail-layered-pose-review-qa.md). 16 lớp có pelvis riêng, stand/dao_ready và walk tại chỗ; viewer hai hướng, nền sáng/tối, scrub/0.25x/1x. Render kiểm tra alpha kết nối 68 pose đạt 15 assertions; equipment/navigation 47 PASS. Gate hình ảnh **PENDING_USER_REVIEW**, không tự duyệt. Giữ phạm vi pilot; chưa chuyển rig này vào map hoặc nhân thêm animation.

**Gate hình ảnh hiện tại: FAILED / cần dựng lại body theo layer.** V03 đã bị người dùng từ chối; xem [hồ sơ lỗi và hướng đã loại](trail-body-visual-recovery.md). Chưa triển khai tính năng tiếp theo. Pose đứng/cầm đao và một chu kỳ walk phải đạt hình ảnh trước khi nhân ra các animation khác; không dùng regression PASS thay gate này.

Ưu tiên hiện tại: rà chất lượng body/animation trước tính năng tiếp theo. [Rà khớp v03](trail-body-joint-audit-qa.md) sửa đăng ký ảnh tại khớp, kéo dài chân, pha trụ/thu chân và tầm tay cất đao; 141 assertions liên quan PASS và hai bảng toàn chu kỳ đã render. Body/demo vẫn chờ người dùng xem lại; chưa mở rộng tính năng hoặc xuất Windows.

Người dùng duyệt riêng trạng thái cất/rút khi leo. Đã sửa [tỷ lệ Trail 01 và kích thước hiển thị v02](trail-body-proportions-qa.md), giữ FSM được duyệt; **235 assertions liên quan PASS**, body quality chờ xem lại. Không export Windows; các gate skill/VFX và nghiệm thu đã hoãn giữ nguyên.

**Mới nhất:** Trail 01 có painted modular source + rig idle/đi chậm/đi/chạy trong equipment lab, [QA](trail-body-rig-qa.md). Đây là first pass, chưa phải demo hoặc animation cuối. Theo người dùng, **không tự export Windows khi chưa có yêu cầu**; [policy hiện hành](development-policy.md) thay các thói quen tự build/ZIP ở lịch sử bên dưới. Skill/VFX riêng và các nghiệm thu đã hoãn giữ nguyên.

Đã có equipment attachment lab opt-in qua Settings: năm profile, cất–leo/trèo–rút, pause/hurt/retry và recovery; **287 assertions liên quan PASS**. [QA](equipment-attachment-qa.md). Đây là kiểm chứng kỹ thuật bằng primitive, chưa thay art vẽ tay hoặc hoàn thiện bộ động tác/chiến đấu. Ưu tiên kế tiếp: nối body source/frame locomotion và chuyển tiếp trang bị authored. Motor đu và skill/VFX riêng chưa triển khai; gate demo/DEFERRED giữ nguyên.

Bổ sung yêu cầu demo: nhân vật có hold profile khi di chuyển theo vũ khí thay được; cất/đeo trước leo–trèo–đu, giữ trang bị hiện trên thân và rút lại sau khi thoát hợp lệ. [Equipment/traversal contract](art-direction/equipment-traversal-contract.md). Đu chưa có motor; chuỗi mới là yêu cầu authoring/triển khai, chưa đánh dấu runtime hoàn tất. Skill/VFX riêng vẫn chờ duyệt demo.

Art authoring: đã có [model Trail 01 và 20 key pose locomotion](art-direction/trail-01/README.md), đã sửa sai lệch tay áo, lập pose index và marker contract. Chưa có animation runtime mới từ sheet. Bước tiếp theo là chuẩn hóa body source/anchor rồi dựng vòng idle/walk/slow_walk/run ở kích thước game trước khi mở rộng locomotion và combat cơ bản bốn vũ khí. Skill/VFX riêng tiếp tục chờ demo được duyệt.

**Phê duyệt mới nhất:** concept tham chiếu đã được người dùng duyệt cho demo nhân vật. Ưu tiên model sheet thống nhất, locomotion đi/chạy/đi chậm/nhảy/lộn/leo/trèo và combat cơ bản **đao, giáo, nỏ, khiên**. [Contract + danh mục animation](art-direction/character-animation-contract.md). Skill/VFX riêng vũ khí DEFERRED_UNTIL_DEMO_APPROVED; chưa coi duyệt concept là duyệt demo. Các clip/trang bị mới hiện là kế hoạch, không phải tính năng runtime đã hoàn tất.

Đã phát triển [reference studies v01](art-direction/reference-studies/README.md) theo 7 ảnh người dùng: ba biến thể nhân vật, NPC, dao/khiên, nhà dài, vật liệu, đồ vật và nhóm ý tưởng tương tác. Giữ style A; chưa duyệt thiết kế cụ thể, chưa đổi gameplay hoặc triển khai tương tác mới. Đề xuất bước nhỏ tiếp theo: chọn/sửa một silhouette rồi làm model sheet và đoạn art test P0. Full export/profiling và nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED.

Art direction: người dùng đã chọn **A — 2D vẽ tay cách điệu** sau so sánh ba hướng. Có [bộ hồ sơ](art-direction/README.md), art bible dự thảo và danh mục đầy đủ nhân vật/vũ khí/VFX/thú/wildlife/quái/lính/boss/đồ vật/môi trường tương tác. Bước tiếp theo là bộ art test P0 nhỏ ở kích thước game thật, không sản xuất hàng loạt hoặc tự duyệt thiết kế cụ thể. Canon văn hóa/chương còn cần nguồn; Copilot còn cần đăng nhập. M4 vẫn IN_PROGRESS, các nghiệm thu đã hoãn giữ nguyên.

Đã thêm runner test → Copilot review khi quota hợp lệ → Codex bàn giao khi quota hết/unknown hoặc provider lỗi. 96 assertions Godot và 16 test điều phối PASS; CLI đã cài cục bộ nhưng preflight thật còn yêu cầu người dùng đăng nhập. Quy trình/giới hạn: [testing agent workflow](testing-agent-workflow.md). Không ảnh hưởng gameplay hoặc mở lại vòng full export/profiling đang DEFERRED.

Bước màn đại diện mới nhất: card mục tiêu/checklist theo trạng thái thật, hướng dẫn theo tình huống, marker đích và notice checkpoint đã có trong tutorial. 140 regression PASS; [QA](tutorial-guidance-qa.md), [brief phác thảo](design/representative-screen-brief.md). Chưa thay layout/cơ chế hoặc chốt art chính thức. M4 vẫn IN_PROGRESS; full export/profiling và nghiệm thu cảm giác chơi/độ khó tiếp tục DEFERRED.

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
