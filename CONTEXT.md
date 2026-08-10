# CONTEXT.md — thêm skill phòng ban mới

Checklist cho agent khi thêm một skill `phong-*` mới vào repo này (hoặc đổi tên/xoá một skill). Mục tiêu: không để danh sách skill lệch nhau giữa plugin manifest, script, docs, eval.

Skill mới luôn có `skills/<slug>/SKILL.md` (+ `assets/`, `references/` nếu có template thật). Sau khi skill đó hoạt động, cập nhật **tất cả** các nơi dưới đây — bỏ sót một chỗ vẫn chạy được nhưng gây lệch dữ liệu (skill không hiện trong plugin, hoặc bị bỏ qua khi audit toàn bộ).

## 1. Plugin manifest — bắt buộc

`.claude-plugin/plugin.json`
- Thêm `<slug>` vào mảng `"skills"`.
- Cập nhật `"description"` (liệt kê tên phòng ban) nếu file này dùng để hiển thị danh sách phòng ban cho người dùng.

Thiếu bước này → skill mới **không được plugin nhận diện**, dù thư mục đã tồn tại.

## 2. Script audit — bắt buộc nếu skill có runtime `.docx`/`.xlsx`

Các script sau có mảng skill mặc định dùng khi chạy **không kèm** `--skills`:

| File | Biến | Dòng (tham khảo) |
|---|---|---|
| `scripts/validate-runtime-assets.js` | `DEFAULT_SKILLS` | ~22–29 |
| `scripts/normalize-runtime-assets.js` | fallback khi thiếu `--skills` | ~14–16 |

Thêm `<slug>` vào cả hai mảng — nếu không, `node scripts/validate-runtime-assets.js` (không tham số) và `node scripts/normalize-runtime-assets.js` (không tham số) sẽ **âm thầm bỏ qua** skill mới khi audit toàn repo.

`scripts/build-runtime-assets.js` (`defaultSkills`, dòng ~18) chỉ là ví dụ mặc định (hiện có 2 skill cũ) — **không bắt buộc** thêm slug mới vào đây, luôn gọi script này kèm `--skills <slug>` tường minh khi build.

Sau khi thêm asset thật:
```bash
node scripts/build-runtime-assets.js --source-root <nguồn> --skills <slug>
node scripts/normalize-runtime-assets.js --skills <slug>
node scripts/validate-runtime-assets.js --skills <slug>
```

## 3. Eval suite — bắt buộc

`evals/evals.json` — mảng phẳng `evals[]`, mỗi phần tử có `target_skill`. Theo quy ước hiện tại (xem `evals/README.md`): mỗi skill có tối thiểu **2 case dương (should_trigger: true) + 1 case biên/âm** (overlap với skill khác, hoặc should_trigger: false). Thêm case mới theo đúng format các case hiện có, không xoá case cũ.

## 4. Tài liệu người dùng — bắt buộc

`docs/huong-dan-su-dung-skill.md`
- Mục 1 (bảng lệnh `/phong-*`): thêm 1 dòng `| Tên phòng | /phong-<slug> |`.
- Mục 3: thêm 1 subsection mới theo đúng khuôn các phòng khác — **Từ khóa** (chép từ trường `description` trong `SKILL.md` của skill mới) + 2–3 **ví dụ câu gõ** + ghi chú đặc biệt nếu có (dữ liệu nhạy cảm, chưa có mẫu thật, quy trình nhiều bước...).

`docs/onboarding-cowork.md`
- Mục 1 ("Cách mời theo phòng ban"): thêm tên phòng vào danh sách.
- Mục 6 (bảng ví dụ câu gõ cho nhân viên không rành kỹ thuật): thêm 1 dòng cùng khuôn bảng hiện có.

`README.md` — thêm tên phòng vào dòng liệt kê một dòng ở đầu file.

## 5. Không cần đụng vào

- `REPORT.md` — báo cáo snapshot có ngày tháng của một lần review đã xong, không phải tài liệu sống; không cập nhật theo mỗi skill mới.
- `scripts/recover-runtime-assets.js` — script khôi phục sự cố asset cụ thể trong quá khứ, không phải registry skill.
- `assets/README.md` riêng của từng skill — nội bộ skill đó, không tham chiếu chéo.

## Thứ tự làm

1. Viết `SKILL.md` + `assets/`/`references/` cho skill mới, chạy build/normalize/validate (mục 2) tới khi sạch.
2. Đăng ký vào `plugin.json` (mục 1).
3. Thêm eval case (mục 3).
4. Cập nhật cả 3 file docs (mục 4).
5. Chạy lại `node scripts/validate-runtime-assets.js` (không tham số) — xác nhận skill mới xuất hiện trong log audit toàn repo.

## Ngôn ngữ chung — Template workflow

**Template**:
File `.docx` trong `assets/` chứa `{{PLACEHOLDER}}` tokens, được dùng làm mẫu để sinh văn bản thật.
_Avoid_: document, file, mẫu (dùng "template" để tránh nhầm với "mẫu chuẩn BHXH")

**Runtime template**:
Template đã qua sanitize — giữ lại placeholder, đã xoá dữ liệu cá nhân thật.
_Avoid_: raw template, source template

**Merge**:
Quy trình điền giá trị thật vào placeholder, sinh file `.docx` output bằng `officecli merge`.
_Avoid_: fill, populate, generate

**Validate**:
Chạy `officecli validate` để kiểm tra cấu trúc OpenXML. Nếu fail → template bị lỗi (thường do `textutil` convert), phải fix trước khi commit.
_Avoid_: check, verify (dùng "validate" cho consistency với officecli)

**Pre-commit gate**:
Git hook chạy `scripts/validate-template.js` trên các file `.docx` staged, block commit nếu template lỗi.
_Avoid_: commit hook, git hook (dùng "pre-commit gate" để rõ loại)

**textutil**:
Công cụ macOS convert `.doc` → `.docx`. **KHÔNG DÙNG** — tạo zip có `./` prefix + relationship rỗng, bị officecli reject.
_Avoid_: macOS convert (dùng "textutil" để cảnh báo rõ)

**LibreOffice headless**:
Cách đúng để convert `.doc` → `.docx`: `libreoffice --headless --convert-to docx input.doc --outdir output/`
_Avoid_: libreoffice (luôn ghi đầy đủ "LibreOffice headless" để phân biệt với GUI)

## Ngôn ngữ chung — Đọc .doc (Word COM)

**Word COM**:
Đọc nội dung file `.doc` (binary OLE) bằng `Word.Application → Documents.Open` qua PowerShell COM — Word mở và đọc **native trong memory**, không có bước convert file. Yêu cầu Windows + MS Word desktop cài sẵn (setup.ps1 tự cài Word-only qua ODT nếu thiếu).
_Avoid_: convert, đọc qua textutil/LibreOffice headless (hai cái đó là *convert* `.doc` → `.docx` — khác bản chất với đọc trực tiếp)

**office-doc**:
Skill đọc `.doc` → xuất Markdown (bảng → `| cột |`), script PowerShell trong `skills/office-doc/scripts/`, agent gọi qua Bash. Chỉ đọc, không merge/sinh file.
_Avoid_: doc reader, office-docx (cái đó đọc `.docx`, không đọc được `.doc`)

## Ngôn ngữ chung — Eval CI

**Eval case**:
Một phần tử trong mảng `evals[]` của `evals/evals.json` — gồm `target_skill`, `should_trigger`, `prompt`, `expected_output`. Nguồn sự thật duy nhất; không tạo bản sao case ở nơi khác (kể cả trong config của công cụ chạy eval).
_Avoid_: test case, eval (dùng trần không rõ nghĩa)

**Structural check**:
Job `validate-evals` — chạy `scripts/run-evals.js` không kèm cờ, không gọi model nào. Chỉ kiểm tra evals.json/skills/plugin.json khớp nhau.
_Avoid_: eval suite, validation (dùng "structural check" để tách khỏi behavior run)

**Behavior run**:
Job chạy toàn bộ eval case qua OpenCode (đã cài skill của chính checkout đó) trỏ vào model tự host, rồi tự chấm bằng `llm-rubric` với chính model đó (self-judge). Report-only — không làm fail job.
_Avoid_: "chạy eval qua OpenCode", "eval qua promptfoo" (dùng "behavior run" thống nhất dù công cụ nền là promptfoo)
