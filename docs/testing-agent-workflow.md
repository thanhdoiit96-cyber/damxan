# Test runner + Copilot / Codex fallback

Đã triển khai bộ điều phối trong `tools/test_pipeline.py`. Test Godot chạy trước và không tiêu thụ credit AI. Copilot chỉ review gói bằng chứng sau test; không sửa mã hoặc tự quyết định PASS. Các vòng full export/profiling vẫn DEFERRED.

## Sử dụng trong phiên Codex

```powershell
py tools/test_pipeline.py
```

Mặc định chạy bảy suite đang liên quan: trail body rig, equipment transition/navigation, tutorial guidance, keybindings, recovery và progress save. Runner không tự export/package Windows. Chọn phạm vi khác và thêm source để review:

```powershell
py tools/test_pipeline.py --suite tutorial_regression --suite recovery_regression --context scripts/levels/guided_tutorial.gd
```

Chỉ chạy test máy, không gọi provider: `py tools/test_pipeline.py --review off`. Đường dẫn Godot đổi bằng `--godot`; Copilot native executable đổi bằng `--copilot`. Không nhận đường dẫn source ra ngoài repo hoặc file secret làm context. Các suite playthrough bị loại khỏi runner này để giữ đúng quyết định hoãn; muốn mở lại dùng checklist đã có.

## Quyết định provider

1. Chạy các suite thật, lưu stdout + engine log; nonzero exit, lỗi script/parse, FAIL hoặc không có assertion PASS đều không được tính là đạt. Exit code cuối phản ánh test, tách biệt trạng thái review.
2. Tìm Copilot CLI cục bộ, gọi RPC `ping` và `account.getQuota` qua SDK stdio transport. Không tạo session AI hoặc gửi prompt trong bước preflight.
3. Chỉ gửi một prompt review khi snapshot `premium_interactions` hợp lệ và còn entitlement, hoặc entitlement là unlimited. Thiếu dữ liệu, API không tương thích, mạng lỗi, chưa đăng nhập hoặc hết quota đều chuyển sang Codex; không suy diễn unknown thành còn credit.
4. Nếu quota/rate limit thay đổi trong lúc review, timeout hoặc lỗi provider, cũng tạo bàn giao Codex. Giới hạn thời gian review mặc định 120 giây; không retry provider liên tục.
5. Copilot nhận log và source chỉ định qua stdin, làm việc ở thư mục bằng chứng riêng, không có tool cho model. Tắt custom instructions/MCP mặc định; không cho shell/write/memory. Không tự chọn GPT bên trong Copilot để lách hạn mức.

RPC quota là snapshot tại thời điểm kiểm tra, không đặt chỗ credit và không đảm bảo các hạn mức tuần/tốc độ còn khả dụng. Giới hạn `--max-ai-credits 1` của CLI là soft limit; runner không thay cấu hình billing hay bật mua thêm. Nếu cần bảo đảm không có chi phí vượt gói, giới hạn chi tiêu phải được đặt ở tài khoản GitHub. Schema quota không nhận diện được sẽ fallback.

## Fallback nghĩa là gì

Mỗi lượt có `.godot/test-runs/<timestamp>/report.json`, `review-packet.txt` và log từng suite. Nếu không review được bằng Copilot, có thêm `CODEX_HANDOFF.md`.

**Trong phiên làm việc này, Codex đọc bằng chứng và tiếp tục review trực tiếp.** Không cần gọi một GPT/API khác, không chuyển credit giữa hai dịch vụ. Nếu chạy runner độc lập ngoài phiên agent, nó chỉ tạo bàn giao; nó không tự khởi chạy một GPT nền hoặc tự đổi model của ứng dụng.

Sau khi thực sự review, Codex ghi nhận bằng:

```powershell
py tools/record_codex_review.py <run-folder> <review-file>
```

Lệnh ghi nhận giữ nguyên kết quả test và trạng thái Copilot ban đầu, thêm bằng chứng review fallback. Review AI hoàn thành không có nghĩa là test đạt hoặc nghiệm thu cảm giác chơi.

## Copilot cục bộ và đăng nhập

Đã cài native Windows x64 CLI **1.0.117** dưới `.godot/agent-tools/copilot-1.0.117`, kiểm tra SHA512 từ metadata npm chính thức. Không cài global hoặc đổi PATH. Cài lại khi cần:

```powershell
py tools/setup_copilot.py
```

Nếu proxy của môi trường không hoạt động, downloader có tùy chọn `--direct`. CLI home/cache và package cache Windows đều đặt dưới `.godot`, không xuất vào game hoặc đưa vào Git. Xóa `.godot` sẽ xóa bản cài/trạng thái CLI cục bộ.

**Bước người dùng còn cần làm:** đăng nhập tài khoản có quyền Copilot trong terminal của mình:

```powershell
powershell -ExecutionPolicy Bypass -File tools/copilot_login.ps1
```

Làm theo device flow của GitHub rồi chạy lại runner. Không gửi token hoặc mã đăng nhập vào chat. Nếu GitHub bị chặn bởi mạng của môi trường, runner tiếp tục dùng nhánh Codex.

## Kiểm chứng hiện tại — 2026-12-01

- 16 test Python cho classifier, lỗi script exit 0, timeout, thiếu CLI, quota hết/unknown, không gọi AI khi quota chưa đủ, và nhánh review thành công có mock: PASS.
- Chạy pipeline thật: guidance 16, keybindings 22, recovery 37, progress save 21 — **96 assertions Godot PASS**.
- CLI native khởi động được. RPC preflight thật trả `authentication_required`; không có prompt AI Copilot nào được gửi.
- Nhánh quota còn và review Copilot thành công hiện mới kiểm tra bằng mock. Chưa tuyên bố review thật bằng Copilot khi chưa đăng nhập.
- Codex hiện tại đã kiểm tra nguồn, test evidence và ghi review fallback. Môi trường vẫn có cảnh báo Godot root certificate store, không có lỗi script trong các suite cuối.

Nguồn giao thức/cách dùng: [Copilot CLI programmatic](https://docs.github.com/en/copilot/how-tos/copilot-cli/automate-copilot-cli/run-cli-programmatically), [usage/quota API](https://docs.github.com/en/copilot/how-tos/copilot-sdk/features/usage-and-billing), [CLI reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference). Native package ghim phiên bản từ npm `@github/copilot-win32-x64`.
