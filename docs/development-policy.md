# Các giới hạn phát triển đang áp dụng

- Chỉ **export/package Windows khi người dùng yêu cầu rõ ràng**. Không tự build ZIP sau mỗi thay đổi. Mặc định làm trong project Godot và chạy test/capture liên quan; không coi ZIP cũ là bản mới nhất.
- Full export playthrough/profiling vẫn DEFERRED theo checklist hiện có; kiểm tra logic/smoke của thay đổi cụ thể tiếp tục.
- Concept/reference direction đã duyệt cho demo, không tự suy ra model/animation production hoặc demo đã được nghiệm thu.
- Skill và VFX chiến đấu riêng từng vũ khí chỉ thiết kế sau khi người dùng duyệt demo nhân vật.
- Tính năng chưa có, pose fallback, geometry chẩn đoán và art first pass phải ghi rõ, không đổi tên thành đã hoàn thiện.
