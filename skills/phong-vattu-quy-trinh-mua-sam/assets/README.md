# assets — phong-vattu-quy-trinh-mua-sam

20 runtime template (17 docx + 3 xlsx), sanitize từ hồ sơ THẬT gói "MS Bộ xét nghiệm virus viêm gan B, C — Vạn Niên" (`../phong-vattu/assets/ho-so-thau/`): mọi dữ liệu cá nhân/gói thầu đã thay bằng `{{KEY}}` (tên người, số QĐ, ngày, giá, nhà thầu, MST, tài khoản, điện thoại...), giữ nguyên căn cứ pháp lý tĩnh. Đã xác minh: quét toàn bộ file không còn tên riêng/MST/tài khoản/giá trị thật; `officecli validate` 0 lỗi mọi file.

| File | Bước | Ghi chú |
|---|---|---|
| `B01-de-xuat-mua-sam.docx` | B1 | nguồn `.doc` → LibreOffice headless |
| `B02-qd-chu-truong.docx` | B2 | nguồn `.doc` |
| `B03-bb-hop-hdkh.docx` | B3 | HĐKH 26 thành viên → `{{HO_TEN_N}}` |
| `B04-qd-phe-duyet-danh-muc-tckt.docx` | B4 | nguồn `.doc` |
| `B05-bang-tham-chieu-gia.xlsx` | B5 | mẫu bảng tham chiếu giá (từ IB2500261479) |
| `B06-bb-hop-tcg-du-toan-khlcnt.docx` | B6 | TCG 35 thành viên |
| `B07-qd-nhiem-vu-du-toan.docx` | B7 | |
| `B08-to-trinh-khlcnt.docx` | B8 | |
| `B09-qd-phe-duyet-khlcnt.docx` | B9 | nguồn `.doc` |
| `B10-bb-hop-tcg-xay-dung-hscg.docx` | B10 | nguồn `.doc`, TCG 35 thành viên |
| `B11-hs-moi-chao-gia.docx` | B11 | bìa HSMCG |
| `B11-pham-vi-cung-cap-02a.xlsx` | B11 | Mẫu 02A phạm vi cung cấp |
| `B14-to-trinh-kq-lcnt.docx` | B14 | nguồn `.doc` |
| `B15-qd-phe-duyet-kqlcnt.docx` | B15 | nguồn `.doc` |
| `B17-hop-dong-kinh-te.docx` | B17 | HĐKT, bên A/B + phụ lục giá, danh mục, E-ĐKC |
| `B20-list-ho-so-yeu-cau.xlsx` | B20 | checklist chứng từ nhà thầu (không cần điền key) |
| `B21-bb-nghiem-thu.docx` | B21 | nguồn `.doc`; hóa đơn 4 đợt → `{{NGAY/SO/GIA_TRI_HOA_DON_N}}` |
| `B22-bb-thanh-ly-hop-dong.docx` | B22 | |
| `B23-mau-08a.docx` | B23 | **mẫu chuẩn dựng tạm — chưa có mẫu viện, chờ bổ sung** |
| `B00-bang-kiem-tra-xac-nhan.docx` | check | dùng chung cho B12, B13, B16, B18, B19 (và B5 khi thiếu số liệu) |

## Giới hạn kỹ thuật

- 8 file nguồn `.doc` convert bằng **LibreOffice headless** (không dùng `textutil` — tạo zip lỗi bị officecli reject).
- Convert xong được sửa tay ở mức XML: chuẩn hoá whitespace, sửa enum `start/end/both` → `left/right/justify` (LibreOffice viết sai schema), bỏ `w:i`/`w:sz`/`w:numFmt` thừa, `tblHeader val="true"`, rFonts giá trị dài. **Đừng convert lại từ `.doc` nếu không áp lại các fix này** — sẽ tái sinh lỗi schema.
- Thành viên HĐKH/TCG: mỗi tên 1 key `{{HO_TEN_N}}` theo thứ tự bảng — đổi người thì điền key khác.
- 2 file xlsx (B05, B11-02A): placeholder nằm trong sharedStrings — merge theo mẫu đã dùng ở `phong-vattu`.
- B23 chưa có mẫu thật của viện — dùng mẫu chuẩn tạm, cập nhật khi có file thật (sanitize + thay vào).
