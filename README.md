# Dam Xan - Godot 2D scaffold

Mới nhất **v07**: đầu tăng thêm khoảng 5%, bàn tay 10%, làm sạch lớp thân áo để bỏ họa tiết vai/cánh tay vẽ trùng và căn lại điểm vai. Xem **P → Equipment attachment lab → Body pose review**. [Ảnh cận đầu–vai–tay và QA](docs/trail-head-hand-shoulder-v07.md). Chất lượng còn chờ xem lại; không xuất Windows.

Lượt chỉnh mới **v06**: tăng nhẹ đầu, thu bề ngang chân, tăng kích thước sandal và thêm chạm gót–tỳ đế–nâng gót–thu chân. Vẫn xem tại **P → Equipment attachment lab → Body pose review**. [Ảnh so sánh, cận chân và QA](docs/trail-proportion-foot-review-v06.md). Dáng v05 chỉ được tạm chấp nhận; tỷ lệ và nhịp chân v06 còn chờ xem lại.

Mới nhất: đã dựng **16 lớp ảnh mới + pose đứng/cầm đao + một chu kỳ walk** trong scene rà hình riêng. Vào **P → Equipment attachment lab → Body pose review** để xem hai hướng trên nền sáng/tối, dừng/kéo pha và xem chậm 0,25×. [Ảnh, cách thử và QA v05](docs/trail-layered-pose-review-qa.md). Đây là bản xem lại, chưa duyệt chất lượng hoặc thay rig gameplay; không xuất Windows.

**Cập nhật mới nhất: body v03 bị người dùng từ chối về tư thế, khớp và chất lượng hình.** Các kết quả test kỹ thuật phía dưới không phải nghiệm thu mỹ thuật. Đã có [đối chiếu và hồ sơ dựng lại nền tảng](docs/trail-body-visual-recovery.md); nguồn anatomy mới chỉ là ảnh tĩnh, thử nghiệm mesh cũng chưa đạt, chưa thay animation runtime.

Trail 01 vừa được rà lại pivot ảnh–khớp, chiều dài chân, bước trụ/thu chân và đường tay cất–rút. [QA v03 và hai bảng toàn chu kỳ](docs/trail-body-joint-audit-qa.md). 141 kiểm tra PASS; chất lượng hình/chuyển động chờ xem lại trong **P → Equipment attachment lab** trước khi phát triển tiếp.

Trail 01 đã được căn lại body/chân/eo và camera gần hơn: **P → Equipment attachment lab → View: near**; có View: wide và Body guides để đối chiếu. [Ảnh và QA v02](docs/trail-body-proportions-qa.md). Trạng thái cất/rút khi leo đã được người dùng duyệt; body/animation mới vẫn chờ xem lại. Không xuất Windows.

Body Trail 01 vẽ tay đã chạy bằng rig 2D trong **P → Equipment attachment lab**, có idle/slow walk/walk/run và grip trang bị. [QA + ảnh](docs/trail-body-rig-qa.md). Chạy trong Godot; **không có Windows export mới**, và chỉ xuất khi bạn yêu cầu. Đây là first pass, chưa phải animation cuối.

Thử chuyển cầm/cất/rút trang bị: **P → Equipment attachment lab (prototype)**. Có năm profile và leo/trèo thật; đây là hình khối kiểm tra socket/state, chưa phải art hoặc combat bốn vũ khí hoàn chỉnh. [Cách thử và QA](docs/equipment-attachment-qa.md).

Trail 01 đã có [model sheet và 20 key pose locomotion](docs/art-direction/trail-01/README.md) để dựng bộ nhân vật đồng bộ. Đây là reference authoring, chưa thay animation runtime hiện tại; skill/VFX riêng vũ khí vẫn chờ duyệt demo.

Concept đã được duyệt để phát triển demo nhân vật đồng bộ: đi/chạy/đi chậm/nhảy/lộn/leo/trèo và chiến đấu cơ bản đao–giáo–nỏ–khiên. [Phạm vi và checklist](docs/art-direction/character-animation-contract.md). Skill và VFX riêng vũ khí chờ duyệt demo; animation/trang bị mới chưa được triển khai chỉ bằng việc duyệt concept.

Concept theo ảnh tham chiếu của người dùng: [nhân vật–trang bị và nhà dài–đồ vật](docs/art-direction/reference-studies/README.md). Hai board mới giữ style A vẽ tay; đây là đề xuất thiết kế chưa duyệt, chưa thay art trong game.

Art direction đã chọn **A — 2D vẽ tay cách điệu** cho bộ thử P0. [Concept so sánh](docs/art-direction/style-comparison-v01.png) · [Art bible và kế hoạch hệ asset](docs/art-direction/README.md). Đây là chọn phong cách; chưa duyệt thiết kế cụ thể hoặc thay art prototype đang chạy.

Luồng test có Copilot/Codex fallback: `py tools/test_pipeline.py` chạy test Godot trước, chỉ gọi Copilot khi xác nhận còn quota; trường hợp không khả dụng bàn giao về Codex hiện tại. Xem [thiết lập và đăng nhập Copilot](docs/testing-agent-workflow.md).

Tutorial mới dùng card mục tiêu có checklist, hướng dẫn theo tình huống và notice checkpoint; xem [ảnh](docs/evidence/tutorial-guidance.png) và [QA](docs/tutorial-guidance-qa.md). Đây là bước hoàn thiện màn đại diện ở trạng thái phác thảo chưa duyệt.

**Đổi phím:** P → Keyboard controls → chọn Primary/Alternate rồi nhấn phím mới. Có kiểm tra trùng, hủy và khôi phục mặc định; cấu hình được lưu. Xem [keyboard QA](docs/keybindings-qa.md). Vòng kiểm tra export toàn tuyến/profiling được [hoãn theo checklist](docs/deferred-export-checklist.md) để ưu tiên hoàn thiện prototype.

Bản Windows độc lập: giải nén [ZIP prototype](builds/DamXanPrototype-Windows-x64.zip), chạy `DamXanPrototype.exe` và giữ `.pck` cạnh file chạy. Xem [Windows export QA](docs/windows-export-qa.md) để biết kết quả kiểm tra, save và lệnh build lại. Đây là phác thảo chưa duyệt.

**Progress save v1:** tutorial tự lưu checkpoint/bài đã mở và khôi phục khi mở game; khu laboratory/boss đã ghé cũng được giữ. N tạo tutorial mới và ghi reset. Chi tiết, phạm vi và kiểm tra mới nhất tại [progress save QA](docs/progress-save-qa.md); mục này thay thế các ghi chú “chỉ lưu trong phiên” ở tài liệu cũ.

**Trạng thái thiết kế: PHÁC THẢO / CHƯA DUYỆT.** Nhân vật, quái, boss, vũ khí, animation, hiệu ứng và props hiện phục vụ prototype, chưa phải thiết kế chính thức. Đã thêm biển đường, đèn checkpoint và cọc cờ đấu trường; xem [route props QA](docs/route-props-qa.md).

Guard, Brute và boss tutorial đã có puppet vector với animation bước, báo đòn, tấn công, hồi chiêu, choáng và gục. Xem [opponent presentation QA](docs/opponent-presentation-qa.md) và [ảnh đối thủ](docs/evidence/opponents.png).

## Tutorial liền mạch — màn mở đầu

**F5** chạy bảy bài: di chuyển → combo → nhảy đôi → parry → hai quái → bám/leo Grove → boss tutorial. **R** thử lại checkpoint và giữ bài đã xong; **E** bắt đầu boss khi sẵn sàng; **N** bắt đầu lại toàn tuyến.

**L** vào laboratory để thử cơ chế riêng. Tại laboratory: **T** mở Grove, **F** mở encounter, **B** mở boss riêng, **N** mở tutorial mới. L giữ tiến trình course trong phiên chơi; N tạo tutorial mới. Tiến trình chưa lưu ra đĩa và bị xóa khi đóng game.

Xem [thiết kế tuyến](docs/design/guided-tutorial.md), [QA](docs/tutorial-qa.md) và [ảnh mở đầu](docs/evidence/tutorial-entry.png).

## Traversal Grove — bản mới

Từ tutorial nhấn **L**, rồi **T** vào nhánh rừng/vách đá riêng. **Space, nhả, Space** để nhảy đôi; **giữ C** để bám mặt đá có dây leo; **W/S** để leo; **W hoặc Space khi treo mép** để trèo lên; **Space trên tường** để bật khỏi tường. Nhả C để buông. **R** về checkpoint, **E** về khu thử cũ.

Nhân vật có 16 clip animation / 46 SVG frame gốc, hiệu ứng traversal và hai checkpoint mới. Xem [ảnh Grove](docs/evidence/grove-overview.png), [báo cáo QA](docs/advanced-traversal-qa.md), [thiết kế nhân vật](docs/design/character-traversal.md), [thiết kế map](docs/design/terrain-and-levels.md) và [animation/VFX](docs/design/animation-vfx-contract.md).

Open project.godot in Godot 4.7.2 and press F5 for the guided tutorial. L opens the standalone laboratory.
A/D or arrow keys: move. Space: jump. Shift: dash. R: respawn. Esc: pause/resume.
All sandbox visuals are original geometric placeholders with no chapter content.

## Structure

- scenes/player: reusable CharacterBody2D scene, foot pivot and collision.
- scenes/levels/tutorial: guided tutorial main scene.
- scenes/levels/sandbox: standalone laboratory and boss tests.
- scenes/levels/chapters: reserved until approved canon is available.
- scenes/enemies, bosses: reusable opponents; ui/vfx scene folders remain available for future composition.
- scripts/player, camera, levels: simulation and presentation scripts.
- scripts/resources: typed Resource definitions.
- scripts/components, services: shared combat components, settings and coordination.
- data/player: editable movement tuning Resource.
- data/attacks, enemies, levels, tutorial: tuning and authored layout/lesson Resources.
- assets/sprites, audio, shaders: reserved licensed assets.
- tests: regression suites, metrics and input-only playthroughs.
- tools: sprite generator and render capture scripts.
- docs: source specifications, contracts, roadmap, canon register, QA and ADR.

Combat now includes a single melee attack (J) and a training dummy with health feedback; R resets the dummy and player. See docs/combat-qa.md for implementation and verification.
Latest: three-hit combo (J during recovery), directional parry (K), player health and one melee enemy AI. E switches between movement start and the combat arena; R resets the encounter. See docs/combo-parry-ai-qa.md for current rules and test evidence.
New mixed encounter: press F to fight Guard and Brute with coordinated attack turns. R retries inside the arena; E leaves. Telegraph bars/arrows and combo-window cues are visible. See docs/encounter-qa.md and docs/evidence/encounter.png for latest verification.
Boss sandbox: B opens the separate two-phase boss arena; E starts, R retries from checkpoint, B returns. See docs/boss-qa.md and docs/evidence/boss.png. Boss patterns are Resources under data/bosses; all content is non-canon placeholder.
The current boss is classified as a tutorial encounter; its easy profile is not the target difficulty for main-level bosses. The center column is now jumpable in both directions. Latest feedback and route checks: [playtest feedback](docs/playtest-feedback.md).
Presentation: P opens shared settings (SFX volume/mute, reduced flash, disable shake, menu/feedback text size). Settings persist separately from progress saves. HP/cooldown bars and HIT/PARRY/HURT feedback are available in both sandboxes. See [presentation QA](docs/presentation-qa.md).
Unused module directories contain .gitkeep only. Progress saves and keyboard remapping are implemented; controller support is not implemented.
Original skill payloads remain in the source Downloads folder, loaded into session context only.
See docs/setup-report.md for verification and limitations.

Player feel/difficulty acceptance is deferred until a representative level, characters and effects are available. Reopen using [the playtest acceptance checklist](docs/playtest-acceptance-checklist.md); presentation development can continue meanwhile.

Movement QA and latest evidence: docs/movement-qa.md.

Khi thất bại hoặc rơi khỏi map, chọn **R / Return to latest checkpoint** hoặc **Choose an unlocked area**. Khu chưa mở bị khóa; quay lại bài cũ giữ lịch sử hoàn thành trong phiên chơi. Xem [recovery QA](docs/recovery-qa.md).
