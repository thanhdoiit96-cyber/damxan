# Production spec — baseline đề xuất

Mở rộng prototype ngày 2026-12-01: đã có double jump, static wall grip/climb, ledge hang/mantle, animation vector và Grove. Các baseline gốc bên dưới được giữ làm lịch sử thiết kế; dùng [profile nhân vật và số đo mới](design/character-traversal.md), [quy chuẩn map](design/terrain-and-levels.md) và [QA thực chạy](advanced-traversal-qa.md) khi thiết kế cho bộ kỹ năng hiện tại.
Core loop: khám phá → vượt địa hình → đánh quái → nhận tài nguyên/kỹ năng → checkpoint → boss → mở tuyến mới. Không thay đổi kết quả sự kiện canon.
## Movement / combat tuning (giá trị thử nghiệm, không phải canon)
| Parameter | Baseline |
|---|---|
| Tile | 32 px |
| Run speed | 260 px/s |
| Acceleration / deceleration | 2200 / 2600 px/s² |
| Gravity / jump velocity | 1800 / -620 px/s |
| Coyote / jump buffer | 100 / 120 ms |
| Dash | 620 px/s, 140 ms, cooldown 650 ms |
| Light attack startup/active/recovery | 90/80/180 ms |
| Parry window | 120 ms |
| Hitstop normal/heavy | 45/80 ms |
| Hurt invulnerability | 450 ms |
Các giá trị phải đo trong sandbox. Jump lý tưởng cao khoảng 107 px, tầm ngang 179 px; khoảng nhảy bắt buộc ban đầu không vượt 70% tầm đo thực tế. Dash không mặc định bất tử; khai báo riêng. Combo 3 đòn, cancel window khai báo từng đòn. Không ép stamina nếu chưa kiểm chứng gameplay.
## Art
Stylized 2D, silhouette rõ, 3–5 lớp parallax, foreground không che hazard. Chọn sprite hand-painted hoặc pixel art sau art test, không trộn tùy tiện. 1080p logical viewport, UI scale. Sprite pivot ở chân, hướng mặc định phải. Animation idle/run/jump/fall/land/dash/attack/hurt/death/parry. Không dùng ảnh tham chiếu như asset nếu thiếu quyền.
## Level
Mỗi chương có entry, tutorial/encounter, checkpoint, climax, exit theo canon; nhánh tùy chọn không thay đổi canon. Demo 10–15 phút, 2 loại quái, 1 boss thử nghiệm 2 phase, 1 shortcut, 1 secret. Boss sandbox không mặc định là boss canon.
## Performance
60 FPS mục tiêu; 16.67 ms/frame, đo p95 và worst spikes; physics 60 Hz. Baseline thử 20 enemy active, 300 particles visible, 4 parallax layers; điều chỉnh theo máy thực tế. Không coi ngân sách là kết quả benchmark.
