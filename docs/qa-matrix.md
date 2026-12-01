# QA matrix (chưa chạy)

Phần bảng bên dưới là matrix kỹ thuật gốc; kết quả thực chạy nằm trong các báo cáo QA theo phiên bản. Cảm giác chơi/độ khó được hoãn theo quyết định ngày 2026-12-01, chờ màn chơi và presentation đại diện. Dùng [checklist nghiệm thu người chơi](playtest-acceptance-checklist.md) để mở lại; các test tự động không thay thế lượt nghiệm thu đó.

Coverage traversal mới (double jump, grip, climb, mantle, headroom, interrupt, checkpoints, animation/VFX) có 37 kiểm tra tại `tests/advanced_traversal_regression.gd`; bằng chứng và input-only route tại [advanced-traversal-qa.md](advanced-traversal-qa.md). Profile nhảy đơn vẫn được thử riêng bằng extra_jumps=0; kết quả đó không có nghĩa prototype hiện tại cấm double jump.

| ID | Scenario | Expected |
|---|---|---|
| MOV01 | Jump 80ms sau rời mép | Coyote jump thành công |
| MOV02 | Jump 100ms trước tiếp đất | Buffer kích hoạt đúng một lần |
| MOV03 | Dash vào tường | Không xuyên collider |
| MOV04 | Pause/death khi giữ input | Không input tồn dư khi resume |
| CBT01 | Hitbox overlap nhiều tick | Một hit/attack/target |
| CBT02 | Cancel ngoài window | Bị từ chối |
| CBT03 | Parry trong/ngoài window | Kết quả đúng config |
| CBT04 | Hitstop rồi pause/resume | Không kẹt time scale |
| AI01 | Player rời leash | Enemy reset hợp lệ |
| AI02 | Enemy chết lúc attack | Không damage muộn |
| BOSS01 | Vượt nhiều threshold một hit | Phase đúng, không lặp |
| BOSS02 | Chết giữa transition rồi retry | Boss và arena reset |
| LVL01 | Tuyến chính với skill hiện có | Đi được không debug cheat |
| LVL02 | Respawn tại checkpoint | Không hazard/spawn overlap |
| SAVE01 | Save/load reward đã nhận | Không nhân thưởng |
| SAVE02 | Save corrupt | Fallback hoặc lỗi rõ |
| UI01 | Controller only | Menu điều hướng được |
| FX01 | Reduced flash/shake | Hiệu ứng giảm, telegraph vẫn rõ |
| PERF01 | Encounter stress 60s | Ghi p95 frame time, memory, hardware |
| CANON01 | So sánh chapter event order | Khớp nguồn đã duyệt |
| BUILD01 | Export và mở build | Chơi được sandbox |
Mỗi run ghi version, OS, GPU, input, command, actual, PASS/FAIL/BLOCKED, evidence. Không tự đánh dấu PASS.
