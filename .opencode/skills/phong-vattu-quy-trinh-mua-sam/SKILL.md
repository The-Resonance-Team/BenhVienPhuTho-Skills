---
name: phong-vattu-quy-trinh-mua-sam
description: "Skill quy trình mua sắm gói thầu (Phòng Vật tư – TBYT, BVĐK tỉnh Phú Thọ): chạy toàn bộ chuỗi 23 bước chào giá trực tuyến rút gọn qua mạng đấu thầu quốc gia — từ đề xuất mua sắm tới mẫu 08A thanh toán. Mỗi bước ra 1 file; bước sau nhận file bước trước làm đầu vào. Dùng ngay khi user nhắc chạy quy trình/mua sắm gói thầu nhiều bước, bước N của quy trình mua sắm, hồ sơ gói thầu theo quy trình, hoặc gửi file của bước trước để làm bước tiếp theo. KHÔNG dùng cho tài liệu mua sắm lẻ một văn bản (dùng phong-vattu)."
---

# Phòng Vật tư – TBYT: Quy trình mua sắm gói thầu (23 bước)

Skill điều phối **một action duy nhất, nhiều bước**: quy trình mua sắm gói thầu vật tư y tế qua **chào giá trực tuyến rút gọn** (CGTTRG) trên mạng đấu thầu quốc gia. Nguồn sự thật của quy trình: sheet "Quy trình và Quản lý Yêu cầu Hồ sơ Gói thầu V12" (cột A thứ tự bước, B tên bước, C đầu vào/đầu ra, D ghi chú).

## Nguyên tắc vận hành (đã chốt thiết kế)

- **Không lưu trạng thái nội bộ.** Mỗi lần gọi là 1 phiên sạch. "Trạng thái" đi theo **file**: bước sau nhận file đầu ra của bước trước (user đính kèm, bất kỳ định dạng nào), skill đọc dữ liệu cần thiết theo mask của bước. User không bao giờ phải tự nhớ — mở đầu luôn show checklist 23 bước, đánh dấu bước đã xong trong phiên.
- **Xác định bước:** đoán từ đầu vào (chữ user gõ, tên file đính kèm) → **luôn confirm** "Tôi sẽ làm bước X — đúng không?" → nếu không đoán được, **hỏi trực tiếp** (fallback).
- **Mỗi bước ra đúng 1 file**, kể cả bước check (B5, B12, B13, B18–20) — các bước này dùng template chung `B00-bang-kiem-tra-xac-nhan.docx`.
- **Bước ngoài năng lực hiện tại** (B5 tự truy xuất MĐTQG, B12 AI đánh giá hồ sơ liên kết): skill **dừng, chờ user tra cứu ngoài** rồi gửi kết quả về, skill tiếp tục điền.
- **Bảo mật:** bước ≥ B6 ghi chú "phải thực hiện trên máy chủ Bệnh viện" (dữ liệu nhạy cảm) — nhắc user khi chạm tới.
- **Đọc nội dung file** (trích xuất dữ liệu từ file đính kèm): nằm ở skill khác (branch đọc doc). Trong skill này: hỏi user các trường cần (danh sách theo mask bước), hoặc nhận text user dán.
- **Template tĩnh**: không tự học vòng đời; mọi file trong `assets/` đã sanitize (dữ liệu thật → `{{KEY}}`).

## 23 bước — mask đầu vào/đầu ra

Quy ước: cột "Nhận từ" = nguồn dữ liệu (file bước trước / user / hệ thống ngoài); cột "Sinh ra" = file đầu ra.

| Bước | Tên (theo sheet) | Nhận từ | Sinh ra (template) |
|---|---|---|---|
| B01 | Đề xuất mua sắm của khoa | user: tên hàng, mục đích, SL ước tính, TCKT, nguồn kinh phí, ngày | `B01-de-xuat-mua-sam.docx` |
| B02 | QĐ phê duyệt chủ trương | file B01 + user: hình thức LCNT, giá trị dự kiến | `B02-qd-chu-truong.docx` |
| B03 | BB họp Hội đồng khoa học (xây dựng TCKT) | file B02 + B01, user: thành phần dự họp, TCKT chốt, SL chốt | `B03-bb-hop-hdkh.docx` |
| B04 | QĐ phê duyệt danh mục, SL, TCKT | file B03 | `B04-qd-phe-duyet-danh-muc-tckt.docx` |
| B05 | Tham chiếu giá trúng thầu 12 tháng (HTMĐTQG) | file B04 + user tra cứu MĐTQG (gửi kết quả về) | `B05-bang-tham-chieu-gia.xlsx` (check — dùng B00 nếu không có số liệu) |
| B06 | BB họp Tổ chuyên gia về dự toán & KHLCNT | file B04 + B05, user: TCG, tổng dự toán | `B06-bb-hop-tcg-du-toan-khlcnt.docx` |
| B07 | QĐ nhiệm vụ và dự toán kinh phí | file B06 | `B07-qd-nhiem-vu-du-toan.docx` |
| B08 | Tờ trình KHLCNT dự toán mua sắm | file B07 | `B08-to-trinh-khlcnt.docx` |
| B09 | QĐ phê duyệt KHLCNT | file B08 | `B09-qd-phe-duyet-khlcnt.docx` |
| B10 | BB họp TCG thống nhất xây dựng HSCG | file B09 + B04 | `B10-bb-hop-tcg-xay-dung-hscg.docx` |
| B11 | TBMT & Hồ sơ mời chào giá TTRG | file B10 + B04, user: đăng tải hệ thống | `B11-hs-moi-chao-gia.docx` + `B11-pham-vi-cung-cap-02a.xlsx` (bảng 02A) |
| B12 | Hệ thống MĐT ghi nhận giá chào & xếp hạng | user: kết quả hệ thống (giá chào, xếp hạng) | check — `B00-bang-kiem-tra-xac-nhan.docx` |
| B13 | Xác nhận chấp thuận trao hợp đồng | user: xác nhận trên hệ thống | check — `B00-bang-kiem-tra-xac-nhan.docx` |
| B14 | Tờ trình phê duyệt KQLCNT | file B12 + B13 + B09 | `B14-to-trinh-kq-lcnt.docx` |
| B15 | QĐ phê duyệt KQLCNT | file B14 | `B15-qd-phe-duyet-kqlcnt.docx` |
| B16 | Thông báo trúng thầu & đăng tải KQ | user: thông báo hệ thống | check — `B00-bang-kiem-tra-xac-nhan.docx` |
| B17 | Hợp đồng kinh tế | file B15 + B09 + HSDT, user: thông tin 2 bên | `B17-hop-dong-kinh-te.docx` |
| B18 | Bảo lãnh thực hiện hợp đồng | user: thư bảo lãnh (ngân hàng) — skill check pháp lý | check — `B00-bang-kiem-tra-xac-nhan.docx` |
| B19 | Hóa đơn tài chính | user: hóa đơn nhà thầu — skill check pháp lý | check — `B00-bang-kiem-tra-xac-nhan.docx` |
| B20 | Bộ chứng từ hàng hóa (CO, CQ, TKHQ, PL, ĐKLH, Catalogue) | user: chứng từ nhà thầu — skill check theo checklist | `B20-list-ho-so-yeu-cau.xlsx` |
| B21 | Biên bản nghiệm thu | file B17–B20 | `B21-bb-nghiem-thu.docx` |
| B22 | Biên bản thanh lý hợp đồng | file B21 | `B22-bb-thanh-ly-hop-dong.docx` |
| B23 | Mẫu 08A (bảng kê thanh toán) | file B17–B22 | `B23-mau-08a.docx` (mẫu chuẩn — **chưa có mẫu viện, chờ bổ sung**) |

## Flow mỗi bước

1. **Xác định bước** (đoán → confirm → fallback hỏi).
2. **Thu thập trường** theo mask bước: hiện 1 lần danh sách trường cần (từ `references/truong-mau.md`), user gõ tay hoặc dán text; nếu có file bước trước, nhận và ghi nhận.
3. **Merge**: `officecli merge assets/<template>.docx <output> --data fields.json` — chỉ merge template trong `assets/`, không tạo bố cục mới.
4. **Validate** file sinh ra bằng `officecli validate`; fail → báo lỗi, không bàn giao.
5. **Xuất file**: `output/phong-vattu-quy-trinh/<ten-goi-thau>/B<NN>-<ten-buoc>.docx` (cố định trong workspace của session), mở thư mục cho user, tên file có số bước.
6. **Cập nhật checklist** 23 bước trong phiên (đã xong → tick), hỏi "làm bước tiếp theo (B<NN+1>)?".

## Quy ước dữ liệu

- Toàn bộ căn cứ pháp lý (Luật/NĐ/TT/QĐ-UBND/QĐ-SYT...) trong template là **tĩnh** — giữ nguyên.
- Dữ liệu gói thầu (tên gói, số QĐ, ngày, giá, nhà thầu, thành viên HĐKH/TCG...) là `{{KEY}}` — user điền.
- Cảnh báo bảo mật từ B06: dữ liệu dự toán/gói thầu phải xử lý trên máy chủ BV.
- Bước ngoài tầm: không bịa số liệu; dừng chờ user.

## Hướng dẫn kỹ thuật

- Trước khi merge: kiểm tra `officecli --version`; đọc `../officecli/references/output-safety.md`.
- `officecli view assets/<template>.docx text` — xem placeholder/trường hiện có (nguồn duy nhất, không đoán).
- Với bảng động (thành viên HĐKH/TCG, danh mục hàng): dùng `officecli get`/`set` theo đường dẫn, xác nhận chỉ số trước khi set.
- Không dùng `textutil`, không `officecli new --prompt` cho tài liệu ký — chỉ merge template có sẵn.
- 8 template nguồn `.doc` trong `../phong-vattu/assets/ho-so-thau/` — nguồn tham khảo, KHÔNG merge trực tiếp (chờ branch đọc doc xử lý).

## Bước 0 — checklist mở đầu

Mỗi session bắt đầu bằng bảng 23 bước có đánh dấu: "Đã xong: B01–B03 · Đang làm: B04". User xác nhận bước đang làm (hoặc nhờ skill đoán từ đầu vào), skill confirm trước khi sinh file.
