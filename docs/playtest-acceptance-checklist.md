# Checklist nghiệm thu cảm giác chơi và độ khó

Trạng thái: **DEFERRED — chờ màn chơi, nhân vật và hiệu ứng cụ thể**.

Phản hồi mô hình đã ghi riêng tại [playtest-feedback.md](playtest-feedback.md): cảm giác chơi còn cơ bản; boss hiện tại phù hợp tutorial. Khi mở lại nghiệm thu, đánh giá tutorial và boss màn chính theo mục tiêu khác nhau; không dùng độ dễ của tutorial để kết luận độ khó toàn game.

Quyết định ngày 2026-12-01: hoãn nghiệm thu cảm giác chơi/độ khó của mô hình placeholder theo yêu cầu người dùng. Tiếp tục phát triển màn chơi, nhân vật, animation, VFX, audio và HUD; không yêu cầu người dùng đánh giá lại trên cùng mô hình hiện tại. Chỉ mở lại nghiệm thu khi đủ điều kiện bên dưới. Đây không phải kết luận PASS hoặc FAIL và không thay thế các kiểm thử logic đã chạy.

## Điều kiện mở lại

- [ ] Có một màn chơi đại diện đi được từ entry → encounter → checkpoint → boss → exit, với kỹ năng được cấp đúng thời điểm.
- [ ] Nhân vật có hình dáng/kích thước gần bản mục tiêu, pivot và collider được đối chiếu; animation chạy, nhảy, dash, đánh, parry, hurt và death đã nối với gameplay.
- [ ] Hai loại quái và boss có animation telegraph/attack/recovery đủ để đọc nhịp, không chỉ dựa vào nhãn debug.
- [ ] Có bộ VFX, âm thanh và HUD đại diện; có thể phân biệt hụt, trúng, parry, nhận damage và chết.
- [ ] Camera, nền/foreground, ánh sáng và mật độ hiệu ứng đủ đại diện cho trải nghiệm dự kiến.
- [ ] Có build hoặc scene chạy ổn định; reset/retry hoạt động; không còn lỗi logic chặn lượt chơi.
- [ ] Các tính năng tùy chọn chưa có được ghi rõ phạm vi: controller, remap, reduced flash/shake, phụ đề hoặc setting âm lượng.
- [ ] Chốt bản build, cấu hình tuning và tuyến màn cần nghiệm thu. Nếu là màn có nội dung truyện, nguồn canon phải được xác minh trước; sandbox không truyện không phụ thuộc điều kiện canon này.

Chỉ khi các điều kiện bắt buộc đã đáp ứng mới mời người chơi nghiệm thu. Tính năng chưa triển khai ghi BLOCKED hoặc N/A có lý do; không tự đánh dấu PASS.

## Phiếu cho mỗi lượt

Sao chép phiếu này vào báo cáo lượt chơi mới, giữ checklist gốc làm mẫu.

| Trường | Ghi nhận |
|---|---|
| Run ID / ngày / người thử | Chưa điền |
| Build / commit hoặc mã phiên bản | Chưa điền |
| Scene / level / checkpoint / tuyến | Chưa điền |
| Phiên bản asset và tuning Resource | Chưa điền |
| Máy / OS / GPU / độ phân giải / chế độ cửa sổ | Chưa điền |
| Keyboard hoặc controller / setting hỗ trợ | Chưa điền |
| Kinh nghiệm game hành động / lần chơi màn này | Chưa điền |
| Mục tiêu trải nghiệm / nhóm người chơi hướng tới | Chưa chốt |
| Video / ảnh / timestamp / bug ID | Chưa điền |
| Kết quả từng mục | NOT_RUN / PASS / FAIL / BLOCKED / N/A kèm lý do |

Các ô bên dưới chỉ đánh dấu khi đã chạy và có ghi nhận. Nếu không đạt, để ô trống và ghi FAIL trong phiếu; ô trống tự nó không có nghĩa là FAIL.

## Trình tự thử

1. Chơi lần đầu với hướng dẫn xuất hiện trong màn, ghi chỗ ngập ngừng hoặc hiểu sai; tránh hướng dẫn miệng trong lúc đánh giá khả năng tự học.
2. Thử có chủ đích từng nhóm bên dưới tại checkpoint; ghi input, thời điểm và kết quả mong đợi/thực tế.
3. Chơi lại sau khi đã hiểu cơ chế; phân biệt khó do chưa học, khó do timing và khó do thông tin không rõ.
4. Thử lại với thiết lập giảm hiệu ứng và thiết bị input thuộc phạm vi hỗ trợ.
5. Chốt các lỗi cần sửa, tuning cần thử và mục cần nghiệm thu lại. Không kết luận độ khó chỉ từ bot hoặc một lượt thắng.

## A — Di chuyển và địa hình

- [ ] A01: Tăng/giảm tốc, đổi hướng và dừng ở mép cho cảm giác kiểm soát được với sprite/animation thật.
- [ ] A02: Nhảy ngắn/giữ nhảy, coyote và jump buffer khớp hình ảnh chân/mép; không có cảm giác bấm đúng nhưng game bỏ input.
- [ ] A03: Dash có hướng, khoảng đi và hồi phục dễ nhận biết; không xuyên tường hoặc gây hiểu nhầm về bất tử.
- [ ] A04: Tuyến bắt buộc đi được với kỹ năng hiện có; không yêu cầu blind jump; bệ hẹp, dốc, trần thấp và moving platform đọc được.
- [ ] A05: Camera theo kịp khi đổi hướng/nhảy/dash; nhìn được điểm tiếp đất và mối đe dọa; respawn không gây mất phương hướng.

## B — Combat, combo và parry

- [ ] B01: Đòn trúng/hụt khớp tầm vũ khí, collider và animation; không có damage vô hình hoặc cảm giác vũ khí xuyên mục tiêu mà không trúng.
- [ ] B02: Startup/active/recovery được cảm nhận qua tư thế/chuyển động, không cần đọc state debug.
- [ ] B03: Người chơi hiểu khi nào có thể nối combo, nối được ba đòn sau khi học; giữ/spam phím không tạo chuỗi ngoài thiết kế.
- [ ] B04: Khi không nối được hoặc không hủy được đòn, phản hồi đủ giải thích nguyên nhân; phân biệt với lỗi mất input.
- [ ] B05: Parry thành công/thất bại phân biệt rõ bằng hình và âm; hướng chặn, cửa sổ và cooldown nhất quán.
- [ ] B06: Hurt, i-frame, knockback/hitstop nếu có không làm mất quyền điều khiển ngoài thời gian dự kiến; thử pause/death trong các trạng thái này.
- [ ] B07: Nhân vật nhận damage/chết có phản hồi rõ, không bị sprite/VFX che mất HP hoặc thời điểm có thể hành động lại.

## C — Hai loại quái và encounter

- [ ] C01: Nhận ra hai loại quái qua silhouette, animation và cách đánh; khác biệt không phụ thuộc màu hoặc tên debug.
- [ ] C02: Telegraph vẫn đọc được trên nền thật và khi có VFX; hướng/tầm đòn không đổi bất ngờ sau tín hiệu đã học.
- [ ] C03: Encounter nhiều quái cho đủ thông tin để né/parry; không gây cảm giác bị đánh không báo từ ngoài khung hình.
- [ ] C04: Thời gian áp sát, luân phiên tấn công và recovery có nhịp; tránh cả khoảng chờ vô nghĩa lẫn áp lực không có cửa phản công.
- [ ] C05: Người chơi chỉ ra được nguyên nhân mỗi lần mất máu/chết và nêu được cách thử khác ở lượt sau.
- [ ] C06: Leash/reset, quái chết giữa đòn và retry không tạo hit muộn, vị trí khó thoát hoặc encounter không kết thúc.

## D — Boss hai phase

- [ ] D01: Nhận biết chuyển phase bằng presentation; không cần đọc thanh debug hoặc biết trước ngưỡng máu.
- [ ] D02: Đòn quét/lao có tín hiệu riêng, phản ánh đúng hướng/tầm; mỗi pattern có phương án tránh hoặc parry được học từ màn.
- [ ] D03: Khoảng hồi phục đủ để người chơi nhận ra và tận dụng cửa phản công; độ dài combo phù hợp cửa này.
- [ ] D04: Phase 2 tăng thử thách theo mục tiêu đã chốt, không tăng độ khó bằng che tín hiệu hoặc thay quy tắc không giải thích.
- [ ] D05: Chết/retry ở trước, trong và sau transition khôi phục đầy đủ boss, arena, camera và checkpoint.
- [ ] D06: Có thể hoàn tất trận bằng kỹ năng được cấp, không cần debug hoặc kiến thức chỉ có từ code; ghi chiến thuật thực tế của người thử.

## E — Presentation và khả năng tiếp cận

- [ ] E01: Nhân vật, đòn đánh, hazard và mục tiêu quan trọng nổi rõ trên nền; foreground/particle không che telegraph.
- [ ] E02: Animation, VFX và âm thanh đồng bộ với event gameplay, kể cả khi cancel, đổi phase và giảm tốc nếu có.
- [ ] E03: Screen shake, flash và hitstop không làm mất dấu nhân vật hoặc gây khó chịu; giảm hiệu ứng vẫn giữ tín hiệu cần thiết.
- [ ] E04: Khi tắt tiếng, tín hiệu nguy hiểm vẫn có hình ảnh rõ; khi nhiều âm thanh chồng nhau, cue quan trọng vẫn phân biệt được.
- [ ] E05: HUD đọc được ở các độ phân giải thuộc phạm vi hỗ trợ, không chồng chữ; pause/menu có focus/input đúng.
- [ ] E06: Thử keyboard/controller/remap và setting hỗ trợ đã triển khai; thông báo và hướng dẫn khớp thiết bị thực dùng.
- [ ] E07: Khung hình ổn định khi nhiều nhân vật/VFX xuất hiện; đo frame time trên máy ghi trong phiếu thay vì suy ra từ cảm giác.

## F — Độ khó, nhịp màn và checkpoint

- [ ] F01: Chốt nhóm người chơi và mức thử thách mong muốn trước khi quyết định “quá khó/quá dễ”.
- [ ] F02: Ghi lần thử, thời gian hoàn tất, số lần chết, HP còn lại và nguồn damage cho từng encounter/boss.
- [ ] F03: So sánh lượt đầu với lượt sau: người chơi tiến bộ nhờ học tín hiệu và kỹ năng; ghi điểm không cải thiện được và nguyên nhân.
- [ ] F04: Phần hướng dẫn cho cơ hội học né/parry/combo an toàn trước encounter bắt buộc dùng chúng.
- [ ] F05: Khoảng cách checkpoint và thời gian quay lại trận không bắt lặp đoạn không liên quan quá mức; nhận diện rõ nơi sẽ respawn.
- [ ] F06: Nhịp khám phá–đánh–nghỉ phù hợp màn; tài nguyên/kỹ năng không tạo softlock hoặc bắt grind ngoài thiết kế.
- [ ] F07: Đánh giá lại sau khi thay đổi asset/timing: khó do thiết kế phải tách khỏi khó do giật khung hình, che hình hoặc phản hồi sai.

Không tự đặt ngưỡng tỷ lệ thắng, số lần chết hoặc thời lượng “chuẩn” khi chưa thống nhất nhóm người chơi/mục tiêu. Số liệu là bằng chứng để thảo luận, không tự động là tiêu chí PASS/FAIL.

## Tổng kết và mở lại sau chỉnh sửa

| Mục ID | Kết quả | Quan sát / timestamp | Lỗi logic hay tuning/presentation | Việc sửa / owner | Build thử lại |
|---|---|---|---|---|---|
| Chưa chạy | NOT_RUN | — | — | — | — |

- [ ] Không còn lỗi chặn chơi, softlock hoặc mất input chưa giải thích trong phạm vi nghiệm thu.
- [ ] Các mục FAIL có quyết định xử lý; các mục N/A/BLOCKED có lý do và phạm vi rõ.
- [ ] Người phụ trách duyệt kết quả, ghi ngày/build và các hạn chế được chấp nhận.
- [ ] Chạy lại regression logic sau khi sửa collider, movement, combat timing hoặc state.
- [ ] Mở lại các mục liên quan khi đổi animation/pivot/collider, bố cục màn/camera, VFX/audio, input hoặc thông số quái/boss; không cần chạy lại toàn bộ nếu thay đổi không ảnh hưởng.

Tài liệu liên quan: [QA matrix kỹ thuật](qa-matrix.md), [movement](movement-qa.md), [combat](combat-qa.md), [combo/parry/AI](combo-parry-ai-qa.md), [encounter](encounter-qa.md), [boss](boss-qa.md). Các báo cáo này là bằng chứng theo phiên bản lịch sử; không dùng để tự tick checklist nghiệm thu người chơi.
