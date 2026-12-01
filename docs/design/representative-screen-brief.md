# Màn đại diện — bản yêu cầu phác thảo

Trạng thái: **DRAFT / CHƯA DUYỆT**. Dùng tuyến tutorial phi canon hiện tại làm nơi kiểm chứng thông tin trên màn hình; chưa chốt thiết kế nhân vật, vũ khí, hệ quái/boss hoặc phong cách mỹ thuật chính thức.

## Mục tiêu bước hiện tại

Người chơi biết việc cần làm, phần còn thiếu để qua gate, vị trí cần tới và checkpoint đang dùng. Hướng dẫn không đòi hỏi nhớ toàn bộ phím hoặc đọc nhãn debug dài. Không thêm cơ chế chiến đấu, độ khó hay nội dung truyện để giải quyết vấn đề trình bày.

## Bố cục triển khai

- Card góc trái: bài hiện tại, checklist việc cần làm, một hướng dẫn theo tình huống và checkpoint.
- Mục chưa làm dùng `[ ]`, đã làm dùng `[done]`; không chỉ dùng màu.
- Marker GOAL đặt ở tọa độ đích của các bài có điều kiện reach_x. Marker không có trigger; điều kiện đến đích vẫn do simulation quyết định.
- Hướng dẫn theo tình huống ưu tiên treo mép, bám tường, mantle, cửa sổ combo và boss chờ bắt đầu; những lúc khác dùng hint của bài.
- Notice checkpoint tồn tại ba giây khi đổi checkpoint, dừng đếm khi pause. Không gọi notice là “đã lưu” vì ghi file có thể thất bại.
- Thanh HP boss đặt dưới card; HP/cooldown nhân vật tiếp tục ở đáy. Khi chết hoặc hoàn thành, card nhường chỗ cho menu phù hợp.
- Hướng dẫn dùng phím chính từ InputBindings, cỡ chữ theo GameSettings; laboratory vẫn giữ nhãn cơ chế dành cho thử nghiệm.

## Ranh giới và việc chưa chốt

Card chỉ đọc proof/health/traversal và trạng thái checkpoint. Nó không ghi proof, tự mở khóa hoặc gọi hoàn thành bài. Đối thủ và địa hình giữ nguyên. Đây mới là một phần của màn đại diện: bố cục map chính thức, tỷ lệ art, nhịp encounter và âm thanh cuối vẫn chưa chốt.

Trước khi sản xuất asset chính thức cần chốt brief nhân vật và vũ khí, silhouette/hành vi từng nhóm đối thủ, vật liệu địa hình và mức độ chi tiết VFX. Với nội dung truyện cần nguồn canon được duyệt. Các ghi chú này chưa phải phê duyệt art hoặc nghiệm thu cảm giác chơi/độ khó.

Kiểm tra toàn tuyến/profiling export vẫn hoãn theo [checklist](../deferred-export-checklist.md).
