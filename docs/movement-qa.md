# M1 — Kiểm thử movement

Ngày chạy: 2026-12-01. Windows, Godot 4.7.2 Compatibility, physics 60 Hz.

## Đã triển khai

- Sáu trạm: chạy/nhảy, mép hẹp, khe 100px, trần thấp, dốc/tường, bệ chuyển động.
- State được cập nhật sau xử lý va chạm; dash dừng khi chạm tường.
- Pause/respawn xóa buffer và khóa input đang giữ đến khi nhả phím. Sau resume cần nhả các phím movement/jump/dash rồi bấm lại.
- Phím Esc tự lặp không làm bật/tắt pause liên tục.

## Bằng chứng tự động

Chạy executable Godot console với các tham số sau từ root dự án:

```text
--headless --path . --script res://tests/movement_regression.gd
--headless --path . --script res://tests/sandbox_smoke.gd
--headless --path . --quit-after 120
```

Cả ba lệnh exit 0. Regression: 17 kiểm tra PASS, 0 FAIL. Smoke cũ PASS. Main scene chạy 120 tick không có lỗi script/runtime.

Regression xác minh: tiếp đất; coyote sau 3 tick rời mép; nhảy đệm trước tiếp đất; chặn nhảy kép; coyote hết hạn; dash không xuyên tường; dash dừng ở tường; cooldown; pause đóng băng; không input tồn dư sau resume; nhận input mới; respawn; tự respawn khi rơi; lên dốc; bệ mang nhân vật; jump cut; trần chặn nhảy.

MOV01/MOV02 mới có bằng chứng cho tình huống trong cửa sổ và hết hạn, chưa đo chính xác các mốc 80ms/100ms trong matrix gốc. Không sửa matrix gốc thành PASS toàn bộ.

Môi trường vẫn báo không ghi được user://logs và không đọc được kho chứng chỉ Windows. Chưa có lỗi gameplay tương ứng trong các lượt headless này.

## Nghiệm thu trực tiếp còn lại

Mở project.godot, nhấn F5. A/D hoặc mũi tên để đi; Space nhảy; Shift dash; R respawn; Esc pause.

1. Qua sáu trạm, so sánh nhấn ngắn/giữ Space và thử dash hai hướng.
2. Đứng trên bệ chuyển động, nhảy khỏi bệ, pause giữa hành trình rồi tiếp tục.
3. Kiểm tra camera khi đổi hướng, sát hai đầu map và respawn; xác nhận nhãn dễ đọc.
4. Kiểm tra cảm giác điều khiển và camera trên cửa sổ thật; chưa có bằng chứng kiểm thử hình ảnh hay benchmark FPS.

M1: IN_PROGRESS cho đến khi nghiệm thu trực tiếp. Controller/remap chưa triển khai. Canon vẫn BLOCKED_CANON. Bước tiếp theo sau nghiệm thu M1: combat một đòn và mục tiêu tập luyện theo contracts.md, rồi mới mở rộng quái/combo.


Latest recovery behavior and verification: [recovery QA](recovery-qa.md). Session snapshots survive scene changes; disk progress saving is not implemented.
