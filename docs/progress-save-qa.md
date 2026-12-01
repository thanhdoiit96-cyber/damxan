# Progress save v1 — 2026-12-01

Game tự lưu tiến trình tutorial khi đổi bài, kích hoạt checkpoint, hoàn thành tuyến, chọn hồi phục hoặc rời tutorial. Khu laboratory và scene boss đã ghé cũng được lưu khi mở khóa. Khi F5/mở game lại, tutorial tự tiếp tục tại checkpoint hợp lệ của bài đã lưu; tuyến đã hoàn thành trở lại màn hoàn thành.

**N bắt đầu tutorial mới và ghi reset vào bản lưu.** Các khu laboratory/boss đã ghé vẫn giữ trạng thái mở khóa. Game có một slot tự lưu, chưa có menu nhiều slot hoặc chọn lịch sử bản lưu.

## Dữ liệu và khôi phục

- File `user://progress-v1.json`, schema 1; preferences vẫn ở `user://settings.cfg` riêng biệt.
- Lưu lesson/frontier, lịch sử bài hoàn thành, checkpoint ID/proof đã chốt và các khu đã mở. Không lưu Node, tọa độ tùy ý, HP, đối thủ đang đánh hoặc đòn đang chạy.
- Mở lại luôn vào tutorial; laboratory/boss đã ghé vẫn có trong danh sách hồi phục. Vị trí thử nghiệm tức thời trong laboratory/boss riêng chưa được khôi phục khi mở ứng dụng.
- Boss đang đánh khôi phục tại điểm an toàn và chờ E, không nối tiếp giữa đòn. Các proof tạm chưa chốt checkpoint có thể phải thực hiện lại.
- Whitelist ID và kiểu dữ liệu được kiểm tra khi đọc. Checkpoint lạ fallback entry và bỏ proof cũ; flow không tương thích bỏ snapshot tutorial. File quá 256 KiB không được đọc.
- Ghi file `.tmp`, flush, giữ bản trước tại `.bak`, rồi đổi tên thay file chính. File chính hỏng thử bản dự phòng; cả hai hỏng bắt đầu an toàn. Schema mới hơn ngăn ghi đè để giữ dữ liệu gốc.
- Lỗi lưu hiện thông báo và giữ tiến trình RAM để tiếp tục phiên; lần cập nhật tiếp theo sẽ thử ghi lại. Không có cam kết chống mất dữ liệu do mất điện ở cấp hệ điều hành.

## Verification

- `tests/progress_save_regression.gd`: 21 PASS, gồm round trip, kiểu/range/ID sai, file hỏng/backup, schema mới, lỗi ghi, N reset và khôi phục vào scene tutorial thực/checkpoint canopy/màn hoàn thành.
- `tests/progress_restart.gd`: hai tiến trình Godot độc lập ghi rồi đọc lại, cả hai PASS.
- Chạy lại tutorial 36, recovery 37, navigation 8, boss 22 và presentation 29: 132 PASS. Tổng 153 regression PASS trong lượt này.
- Tutorial và Grove input-only playthrough PASS. Lỗi script do deferred callback sau scene detach đã được sửa và recovery chạy lại sạch.
- Headless mặc định tắt persistence của autoload để regression không đọc/ghi save người chơi. Kiểm tra persistence bật rõ ràng ở service riêng và dùng file tạm dưới `.godot`, xóa sau kiểm tra. Không sửa bản lưu thật.
- Môi trường Windows vẫn báo root certificate store; runtime cuối không có lỗi script.

Toàn bộ art/gameplay hiện tại vẫn là phác thảo chưa duyệt. M4 vẫn IN_PROGRESS và nghiệm thu cảm giác chơi/độ khó vẫn DEFERRED. Bước tiếp theo đề xuất: đóng gói bản chạy Windows và kiểm tra save/load cùng luồng tutorial trong bản export.
