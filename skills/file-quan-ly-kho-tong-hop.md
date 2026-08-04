# Tổng hợp file: Mẫu 1 - File quản lý kho.xlsx

## 1. Thông tin chung

- **Tên file:** Mẫu 1 - File quản lý kho.xlsx
- **Năm tài chính:** 2022
- **Kỳ báo cáo:** Tháng 3/2022 (từ 01/03/2022 đến 31/03/2022)
- **Địa điểm:** Bến Dương

## 2. Cấu trúc file

File gồm **3 sheet:**

| Sheet | Mô tả |
|-------|--------|
| **Calendar** | Lịch năm 2022 (12 tháng), dùng để đổi năm tùy ý |
| **ThongtinDN** | Mẫu thông tin doanh nghiệp (chưa điền) |
| **Tonghop** | Tổng hợp vật tư nhập – xuất – tồn (sheet chính) |

---

## 3. Sheet "ThongtinDN" — Thông tin doanh nghiệp

| Trường | Giá trị |
|--------|---------|
| Tên đơn vị | _(chưa điền)_ |
| Địa chỉ | _(chưa điền)_ |
| MST | _(chưa điền)_ |
| Giám đốc | _(chưa điền)_ |
| Kế toán | _(chưa điền)_ |
| Yêu cầu vật tư | _(chưa điền)_ |
| Năm tài chính | **2022** |
| Tháng báo cáo | **3** |
| Từ ngày | **01/03/2022** |
| Đến ngày | **31/03/2022** |

---

## 4. Sheet "Tonghop" — Tổng hợp vật tư nhập/tồn

### 4.1. Cột bảng

| Cột | Ý nghĩa |
|-----|---------|
| STT | Số thứ tự (1–99) |
| Mã VT | Mã vật tư |
| Tên vật tư | Tên mặt hàng |
| Đơn vị | Đơn vị tính |
| Tồn đầu kỳ — Số lượng | SL còn lại đầu kỳ |
| Tồn đầu kỳ — Thành tiền | Tiền giá trị tồn đầu kỳ |
| Nhập trong kỳ — Số lượng | SL nhập trong tháng 3/2022 |
| Nhập trong kỳ — Thành tiền | Tiền giá trị nhập trong kỳ |
| Xuất trong kỳ — Số lượng | SL xuất trong tháng 3/2022 |
| Xuất trong kỳ — Thành tiền | Tiền giá trị xuất trong kỳ |
| Tồn cuối kỳ — Số lượng | SL còn lại cuối kỳ |
| Tồn cuối kỳ — Thành tiền | Tiền giá trị tồn cuối kỳ |
| Đơn giá xuất BQGQ — SL | Số lượng đơn giá |
| Đơn giá xuất BQGQ — TT | Thành tiền theo đơn giá |
| Đơn giá xuất BQGQ — Mã VT | Mã vật tư (lặp lại) |
| Đơn giá xuất BQGQ — Đơn giá | Đơn giá xuất trung bình |

### 4.2. Tổng cộng toàn bộ file

| Chỉ tiêu | Số lượng | Thành tiền (VNĐ) |
|----------|----------|-----------------|
| **Tồn đầu kỳ** | — | **29.700.000** |
| **Nhập trong kỳ** | — | **231.129.502** |
| **Xuất trong kỳ** | 0 | 0 |
| **Tồn cuối kỳ** | — | **260.829.502** |

> **Nhận xét:** Không có mặt hàng nào xuất trong kỳ tháng 3/2022. Tổng giá trị nhập kho ~231 triệu VNĐ.

---

## 5. Danh sách chi tiết 99 mặt hàng

### 5.1. Các mặt hàng có nhập trong kỳ (13 mặt hàng, tổng ~231 triệu)

| STT | Mã VT | Tên vật tư | Đơn vị | Nhập SL | Nhập TT (VNĐ) | Tồn cuối SL | Tồn cuối TT (VNĐ) |
|-----|-------|-----------|--------|---------|--------------|-------------|------------------|
| 1 | BXS 100 | Bánh xe sắt 100 | bộ | 988 | 16.400.800 | 992 | 16.700.800 |
| 42 | QH3.2 | Que hàn KT 6013 | kg | 900 | 17.263.638 | 904 | 17.563.638 |
| 43 | QH 421 3.2 | Que hàn 421 3.2 | kg | 900 | 17.345.457 | 904 | 17.645.457 |
| 44 | QH421 2.5 | Que hàn 421 2.5 | kg | 800 | 16.436.360 | 804 | 16.736.360 |
| 50 | S 6 | Sắt D6 | kg | 2.147 | 35.640.200 | 2.151 | 35.940.200 |
| 51 | S 8 | Sắt 8 | kg | 1.080 | 17.820.000 | 1.084 | 18.120.000 |
| 76 | TL | Tôn lạnh | kg | 2.478,62 | 36.165.544 | 2.482,62 | 36.465.544 |
| 83 | X92 | Xìng A92 | lít | 110 | 2.290.000 | 114 | 2.590.000 |
| 89 | Thephop | Thép hộp các loại | kg | 146.646,8 | 141.124.035 | 146.650,8 | 144.240.035 |
| 90 | Satla | Sắt lá các loại | kg | 259,7 | 3.636.060 | 263,7 | 3.936.060 |
| 93 | Thachcao | Thạch cao lagyp mini | tấm | 112 | 2.290.400 | 116 | 2.590.400 |
| 94 | TOVHMK | Thép ống vuông hộp mạ kẽm | kg | 564,2 | 10.375.638 | 568,2 | 10.675.638 |
| 95 | QHKR3000 - 3.2x350 | Que hàn KR3000 - 3.2x350 | kg | 300 | 8.290.908 | 304 | 8.590.908 |
| 96 | QHKR3000 - 2.6x350 | Que hàn KR3000 - 2.6x350 | kg | 300 | 8.481.819 | 304 | 8.781.819 |
| 97 | Thepla | Thép lá | kg | 933 | 14.545.470 | 937 | 14.845.470 |
| 98 | Thepongtron | Thép ống trơn các loại | kg | 71,3 | 1.181.726 | 75,3 | 1.481.726 |
| 99 | SonmauDCC | Sơn màu DCC Dd Benzo (20kg) | thùng | 5 | 3.809.090 | 9 | 4.109.090 |
| 86 | KT10ly | Kính trọng 10 ly | m2 | 4 | 300.000 | 4 | 300.000 |
| 88 | Thepvuong | Thép vuông các loại | kg | 317,9 | 5.032.357 | 321,9 | 5.332.357 |

**Tổng nhập trong kỳ: ~231.129.502 VNĐ**

### 5.2. Các mặt hàng không nhập — không xuất (86 mặt hàng)

Các mặt hàng này có **tồn đầu kỳ = 4 đơn vị mỗi mặt** (trị giá 300.000/mỗi), không nhập, không xuất trong kỳ, chỉ để danh mục theo dõi:

| STT | Mã VT | Tên vật tư | Đơn vị | Tồn đầu cuối | Đơn giá (VNĐ) |
|-----|-------|-----------|--------|-------------|--------------|
| 2 | BXS 120 | Bánh xe sắt 120 | bộ | 4 | 75.000 |
| 3 | CM | Cát mịn | m3 | 4 | 75.000 |
| 4 | BM | Bột màu | kg | 4 | 75.000 |
| 5 | CVHT | Cát vàng hạt to | m3 | 4 | 75.000 |
| 6 | CVM | Cát vàng mịn | m3 | 4 | 75.000 |
| 7 | C21D | Co 21D | cái | 4 | 75.000 |
| 8 | C45 | Co 45 90M | cái | 4 | 75.000 |
| 9 | C90 | Co 90 BM | cái | 4 | 75.000 |
| 10 | ? 1*2 | Ống 1*2 | m3 | 4 | 75.000 |
| 11 | D4*6 | Ống 4*6 | m3 | 4 | 75.000 |
| 12 | ?CP | Ống cống phối | m3 | 4 | 75.000 |
| 13 | ?H | Ống hắt | m3 | 4 | 75.000 |
| 14 | ?CL | Đinh các loại | kg | 4 | 75.000 |
| 15 | ?d | Đinh đũa | kg | 4 | 75.000 |
| 16 | G20*25 | Gạch 20*25 | thùng | 4 | 75.000 |
| 17 | GC 65*10 | Gạch chữ 65*10 | viên | 4 | 75.000 |
| 18 | GM 25*25 | Gạch men 25*25 | thùng | 4 | 75.000 |
| 19 | GM 25*40 | Gạch men 25*40 | thùng | 4 | 75.000 |
| 20 | GM 40*40 | Gạch men 40*40 | thùng | 4 | 75.000 |
| 21 | Gop | Gạch ốp | thùng | 4 | 75.000 |
| 22 | GT 4*8 | Gạch thô 4*8 | viên | 4 | 75.000 |
| 23 | G V24 25*40 | Gạch V24 (25*40) | thùng | 4 | 75.000 |
| 24 | GC | Gờ chống | m3 | 4 | 75.000 |
| 25 | GVK | Gờ ván khuôn | m3 | 4 | 75.000 |
| 26 | GVKCT | Gờ VK cầu cống tắc | m3 | 4 | 75.000 |
| 27 | GVKC | Gờ VK chống | m3 | 4 | 75.000 |
| 28 | GS | Gờng soi | cái | 4 | 75.000 |
| 29 | KB | Kém bọc | kg | 4 | 75.000 |
| 30 | KG | Kém gai | kg | 4 | 75.000 |
| 31 | KDO 200G | Keo dán ống PVC 200g | tuýp | 4 | 75.000 |
| 32 | K5L | Kính 5 ly | tấm | 4 | 75.000 |
| 33 | KT4ly | Kính tròn 4 ly | tấm | 4 | 75.000 |
| 34 | LB40 | Lưới B40 | m2 | 4 | 75.000 |
| 35 | NT | Nhôm thanh | kg | 4 | 75.000 |
| 36 | OIN | Ống inox | kg | 4 | 75.000 |
| 37 | OuPVC 21 | Ống uPVC 21x1.6x4 | m | 4 | 75.000 |
| 38 | OuPVC 27 | Ống uPVC 27x1.8x4 | m | 4 | 75.000 |
| 39 | OuPVC34*2 | Ống uPVC 34*2.0 BM | m | 4 | 75.000 |
| 40 | OuPVC42*2.1 | Ống uPVC 42*2.1 | m | 4 | 75.000 |
| 41 | OuPVC90*2.9 | Ống uPVC 90*2.9BM | m | 4 | 75.000 |
| 45 | QH 6013 4.0 | Que hàn 6013 4.0 | kg | 4 | 75.000 |
| 46 | S 10 | Sắt D10 | kg | 4 | 75.000 |
| 47 | S 12 | Sắt D12 | kg | 4 | 75.000 |
| 48 | S 14 | Sắt D14 | kg | 4 | 75.000 |
| 49 | S 16 | Sắt D16 | kg | 4 | 75.000 |
| 52 | SN | Sơn dầu | kg | 4 | 75.000 |
| 53 | SN Matex | Sơn nước Matex | thùng | 4 | 75.000 |
| 54 | SN sfast 18l | Sơn nước Sfast 18 lít | thùng | 4 | 75.000 |
| 55 | SN sfast 3.8 | Sơn nước Sfast 3.8 lít | lon | 4 | 75.000 |
| 56 | SN sfast ex 18l | Sơn nước Sfast ex 18 lít | thùng | 4 | 75.000 |
| 57 | SN T-16Y | Sơn nước T-16Y | kg | 4 | 75.000 |
| 58 | T21D | Tê 21° BM | cái | 4 | 75.000 |
| 59 | T27D | Tê 27° BM | cái | 4 | 75.000 |
| 60 | T90 | Tê 90BM | cái | 4 | 75.000 |
| 61 | TTDK<=10 | Thép DK<=10 | kg | 4 | 75.000 |
| 62 | TH | Thép hình | kg | 4 | 75.000 |
| 63 | THv50 | Thép hình V50 | kg | 4 | 75.000 |
| 64 | THVMK | Thép hộp vuông mạ kẽm | kg | 4 | 75.000 |
| 65 | TKR 304 | Thép không rơ 304 | kg | 4 | 75.000 |
| 66 | TOH | Thép ống hộp | kg | 4 | 75.000 |
| 67 | TOHX1.2 | Thép ống hộp X1x2 | kg | 4 | 75.000 |
| 68 | TT | Thép tấm | kg | 4 | 75.000 |
| 69 | TT16 | Thép tấm 16ly | kg | 4 | 75.000 |
| 70 | TT6 | Thép tấm 6ly | kg | 4 | 75.000 |
| 71 | TT8 | Thép tấm 8ly | kg | 4 | 75.000 |
| 72 | TT4*6 | Thép tròn 4*6 | kg | 4 | 75.000 |
| 73 | TV | Thép ván T12 | kg | 4 | 75.000 |
| 74 | TV 60*1.4 | Thép vuông 60*1.4 | kg | 4 | 75.000 |
| 75 | Tha | Thuốc hàn | kg | 4 | 75.000 |
| 77 | TMK | Tôn mạ kẽm | kg | 4 | 75.000 |
| 78 | TM | Tôn màu | kg | 4 | 75.000 |
| 79 | V 27D | Van 27° SB 006 | cái | 4 | 75.000 |
| 80 | VTX | Vít tốc xoay | con | 4 | 75.000 |
| 81 | VCL | Vải công long | thùng | 4 | 75.000 |
| 82 | XGT | Xà gồ thép | kg | 4 | 75.000 |
| 84 | XMCT | Xi măng công thanh | tấn | 4 | 75.000 |
| 85 | XM 40 | Xi măng PC 40 | kg | 4 | 75.000 |
| 87 | Thepv | Thép V các loại | kg | 4 | 75.000 |
| 91 | SLG322 | Sơn lót G322 Mal BenZo (26kg) | thùng | 4 | 75.000 |
| 92 | S8,10,12 | Thép D8, D10, D12 | kg | 4 | 75.000 |
| 100 | KT10ly | Kính trọng 10 ly (lặp) | m2 | 4 | 75.000 |

> **Lưu ý:** Nhiều mã VT có tên bị mất ký tự do encoding (ký tự ? thay thế cho tiếng Việt như Ô, Ô, Ế...). Đây là vật liệu xây dựng: thép, ống nước, gạch, sơn, kính, đinh ốc, que hàn, tôn.

---

## 6. Phân nhóm vật tư

| Nhóm | Số lượng mặt hàng | Ghi chú |
|------|------------------|---------|
| Thép các loại | ~25 | Thép hộp, thép tấm, sắt,D6-D16, thép vuông, thép lá, tôn |
| Ống nước nhựa | ~8 | uPVC, ống inox, cống |
| Que hàn | ~6 | KT 6013, 421, KR3000, thuốc hàn |
| Sơn các loại | ~7 | Sơn dầu, sơn nước, sơn lót, sơn màu |
| Gạch, gốm | ~8 | Gạch men, gạch ốp, gạch thô |
| Kính | ~3 | Kính 5 ly, kính tròn 4 ly, kính trọng 10 ly |
| Đinh, vít, ốc | ~5 | Đinh, vít, kẹp |
| Cát, xi măng | ~3 | Cát mịn, cát vàng, xi măng PC40 |
| Thiết bị khác | ~15 | Bánh xe, Van, lưới B40, thạch cao,... |

---

## 7. Đánh giá chung

- **Kỳ báo cáo:** Tháng 3/2022, đầu năm tài chính 2022.
- **Tình trạng kho:** Không có xuất hàng — tất cả toàn bộ 99 mặt hàng không xuất trong kỳ. Đây là kho **mới thành lập hoặc đầu năm**, hàng mới nhập về lưu kho.
- **Tổng giá trị kho:** 260.829.502 VNĐ (~261 triệu).
- **Nhóm vật tư chủ lực:** Stel (thép hộp, sắt, thép tấm, tôn): chiếm ~165 triệu/231 triệu giá trị nhập (~71%).
- **Số mặt hàng:** 99 mặt hàng vật tư, chủ yếu phục vụ thi công xây dựng dân dụng / hạ tầng.
- **Mẫu kế kho:** Standard (kiểu kế kho nhập-xuất-tồn thông dụng của Việt Nam).

---

*File được tổng hợp từ: `Mẫu 1 - File quản lý kho.xlsx`*
*Ngày tổng hợp: 2026-07-30*
