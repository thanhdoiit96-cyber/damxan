# Windows prototype export — 2026-12-01

Ưu tiên hiện tại đã điều chỉnh: vòng playthrough toàn tuyến/profiling hoãn theo [checklist](deferred-export-checklist.md). ZIP mới có [đổi phím](keybindings-qa.md); smoke export kiểm tra lưu/đọc `controls.cfg` qua hai tiến trình và giao diện Keyboard controls. Các đề xuất profiling ở cuối báo cáo là hạng mục quay lại sau.

**DRAFT / PHÁC THẢO CHƯA DUYỆT.** Bản Windows x86_64 chạy độc lập bằng Godot 4.7.2 release template, OpenGL Compatibility. Không cần cài Godot để chơi. Đây là bản thử nội bộ, chưa ký mã số; chưa nghiệm thu cảm giác chơi, độ khó hoặc thiết kế hình ảnh chính thức.

## Chạy bản đóng gói

Giải nén `builds/DamXanPrototype-Windows-x64.zip`, mở thư mục DamXanPrototype và chạy `DamXanPrototype.exe`. Giữ `.pck` cạnh `.exe`. Có README tiếng Việt, launcher console tùy chọn, giấy phép Godot/thư viện, manifest SHA256 từng file và checksum ZIP bên cạnh gói.

Save mặc định: `%APPDATA%\Godot\app_userdata\DamxanProject\progress-v1.json`; preferences ở `settings.cfg` cùng thư mục. Bản editor và bản export dùng chung tên ứng dụng nên cùng vị trí save. N reset tutorial. Hướng dẫn đầy đủ về dữ liệu: [progress save QA](progress-save-qa.md).

## Build tái lập

Tại root dự án:

```powershell
py tools/fetch_windows_templates.py
powershell -ExecutionPolicy Bypass -File tools/build_windows.ps1
powershell -ExecutionPolicy Bypass -File tools/verify_windows.ps1 -Render
py tools/package_windows.py
```

Build script nhận `-Godot <đường dẫn console editor>` nếu editor ở vị trí khác. Template được đặt cục bộ dưới `.godot/windows-templates`, không cài vào thư mục hệ thống. Downloader chỉ lấy các entry Windows x86_64 bằng HTTP Range từ ZIP chính thức và zipfile kiểm tra CRC khi giải nén. Nguồn: [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/), [release assets chính thức](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable); quy trình theo [tài liệu export Godot](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html).

`Windows Prototype` loại tests/tools/docs khỏi PCK. `Windows QA` có custom feature `export_qa` và scene harness riêng; không nằm trong ZIP giao cho người chơi. Export QA không tự đọc/ghi save thật khi startup. Harness bật persistence vào đường dẫn fixture `.godot/export-progress.json`, nên không thay tiến trình của người chơi.

## Kết quả kiểm tra

- Release executable khởi động tutorial thành công từ PCK, không cần editor.
- Hai tiến trình QA export riêng biệt ghi rồi đọc lại bài traversal, checkpoint canopy, lịch sử hoàn thành và khu Grove đã mở.
- Cả hai kiểm tra asset nhân vật/đối thủ/props, chết mở menu và pause, retry hồi HP, nhận input di chuyển và nhảy đôi.
- Một lượt QA có đồ họa chạy trên Intel UHD Graphics 630, khôi phục checkpoint và xuất [ảnh render từ bản Windows](evidence/windows-export.png).
- Gói ZIP kiểm tra CRC và tạo SHA256; bản QA/harness không được giao trong ZIP.
- Đây là fixture kiểm thử checkpoint và một đoạn gameplay trong bản export; chưa phải full tutorial input-only playthrough trong executable. Full tutorial đã có playthrough ở project; kiểm thử toàn tuyến trong bản export và trên máy Windows khác vẫn cần bổ sung.
- Môi trường có lỗi đọc root certificate store; editor export còn báo không ghi được editor settings ngoài workspace. Hai cảnh báo môi trường này không chặn tạo executable/PCK. Các runtime kiểm tra cuối không có lỗi script hoặc resource thiếu.

M4 vẫn IN_PROGRESS; nghiệm thu cảm giác chơi/độ khó DEFERRED. Đề xuất tiếp theo: profiling và kiểm tra toàn tuyến trên bản export để tìm lỗi/điểm nghẽn trước khi mở rộng vertical slice.
