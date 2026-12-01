# Roadmap / dependency gates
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
