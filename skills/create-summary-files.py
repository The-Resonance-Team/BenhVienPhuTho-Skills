#!/usr/bin/env python3
"""Tạo file .docx và .xlsx tổng hợp nội dung file 'Mẫu 1 - File quản lý kho.xlsx'"""

from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter
import datetime

# ─────────────────────────────────────────────
# Phần 1: Tạo file Word (.docx)
# ─────────────────────────────────────────────

doc = Document()

# Style
style = doc.styles['Normal']
style.font.name = 'Times New Roman'
style.font.size = Pt(13)

# Tiêu đề chính
doc.add_heading('TỔNG HỢP FILE: MẪU 1 - FILE QUẢN LÝ KHO', level=0)
doc.add_paragraph('')

# 1. Thông tin chung
doc.add_heading('1. THÔNG TIN CHUNG', level=1)
info_data = {
    'Tên file': 'Mẫu 1 - File quản lý kho.xlsx',
    'Năm tài chính': '2022',
    'Kỳ báo cáo': 'Tháng 3/2022 (từ 01/03/2022 đến 31/03/2022)',
    'Địa điểm': 'Bến Dương'
}
table = doc.add_table(rows=1, cols=2)
table.style = 'Table Grid'
for key, value in info_data.items():
    row = table.add_row()
    row.cells[0].text = key
    row.cells[1].text = value

doc.add_paragraph('')

# 2. Cấu trúc file
doc.add_heading('2. CẤU TRÚC FILE', level=1)
struct_data = [
    ('Calendar', 'Lịch năm 2022 (12 tháng), dùng để đổi năm tùy ý'),
    ('ThongtinDN', 'Mẫu thông tin doanh nghiệp (chưa điền)'),
    ('Tonghop', 'Tổng hợp vật tư nhập – xuất – tồn (sheet chính)'),
]
table = doc.add_table(rows=1, cols=2)
table.style = 'Table Grid'
for sheet_name, desc in struct_data:
    row = table.add_row()
    row.cells[0].text = sheet_name
    row.cells[1].text = desc

doc.add_paragraph('')

# 3. Sheet ThongtinDN
doc.add_heading('3. SHEET "ThongtinDN" — THÔNG TIN DOANH NGHIỆP', level=1)
tdn_data = [
    ('Tên đơn vị', '_chưa điền_'),
    ('Địa chỉ', '_chưa điền_'),
    ('MST', '_chưa điền_'),
    ('Giám đốc', '_chưa điền_'),
    ('Kế toán', '_chưa điền_'),
    ('Yêu cầu vật tư', '_chưa điền_'),
    ('Năm tài chính', '2022'),
    ('Tháng báo cáo', '3'),
    ('Từ ngày', '01/03/2022'),
    ('Đến ngày', '31/03/2022'),
]
table = doc.add_table(rows=1, cols=2)
table.style = 'Table Grid'
for key, value in tdn_data:
    row = table.add_row()
    row.cells[0].text = key
    row.cells[1].text = value

doc.add_paragraph('')

# 4. Sheet Tonghop
doc.add_heading('4. SHEET "Tonghop" — TỔNG HỢP VẬT TƯ NHẬP/TỒN', level=1)

doc.add_heading('4.1. Cột bảng', level=2)
cols_data = [
    ('STT', 'Số thứ tự (1–99)'),
    ('Mã VT', 'Mã vật tư'),
    ('Tên vật tư', 'Tên mặt hàng'),
    ('Đơn vị', 'Đơn vị tính'),
    ('Tồn đầu kỳ — Số lượng', 'SL còn lại đầu kỳ'),
    ('Tồn đầu kỳ — Thành tiền', 'Tiền giá trị tồn đầu kỳ'),
    ('Nhập trong kỳ — Số lượng', 'SL nhập trong tháng 3/2022'),
    ('Nhập trong kỳ — Thành tiền', 'Tiền giá trị nhập trong kỳ'),
    ('Xuất trong kỳ — Số lượng', 'SL xuất trong tháng 3/2022'),
    ('Xuất trong kỳ — Thành tiền', 'Tiền giá trị xuất trong kỳ'),
    ('Tồn cuối kỳ — Số lượng', 'SL còn lại cuối kỳ'),
    ('Tồn cuối kỳ — Thành tiền', 'Tiền giá trị tồn cuối kỳ'),
    ('Đơn giá xuất BQGQ — SL', 'Số lượng đơn giá'),
    ('Đơn giá xuất BQGQ — TT', 'Thành tiền theo đơn giá'),
    ('Đơn giá xuất BQGQ — Mã VT', 'Mã vật tư (lặp lại)'),
    ('Đơn giá xuất BQGQ — Đơn giá', 'Đơn giá xuất trung bình'),
]
table = doc.add_table(rows=1, cols=2)
table.style = 'Table Grid'
for key, value in cols_data:
    row = table.add_row()
    row.cells[0].text = key
    row.cells[1].text = value

doc.add_paragraph('')

doc.add_heading('4.2. Tổng cộng toàn bộ file', level=2)
total_data = [
    ('Tồn đầu kỳ', '—', '29.700.000'),
    ('Nhập trong kỳ', '—', '231.129.502'),
    ('Xuất trong kỳ', '0', '0'),
    ('Tồn cuối kỳ', '—', '260.829.502'),
]
table = doc.add_table(rows=1, cols=3)
table.style = 'Table Grid'
table.cell(0, 0).text = 'Chỉ tiêu'
table.cell(0, 1).text = 'Số lượng'
table.cell(0, 2).text = 'Thành tiền (VNĐ)'
for row_data in total_data:
    row = table.add_row()
    row.cells[0].text = row_data[0]
    row.cells[1].text = row_data[1]
    row.cells[2].text = row_data[2]

doc.add_paragraph('')
p = doc.add_paragraph('Nhận xét: Không có mặt hàng nào xuất trong kỳ tháng 3/2022. Tổng giá trị nhập kho ~231 triệu VNĐ.')

doc.add_paragraph('')

# 5. Danh sách chi tiết
doc.add_heading('5. DANH SÁCH CHI TIẾT 99 MẶT HÀNG', level=1)

doc.add_heading('5.1. Các mặt hàng có nhập trong kỳ (13 mặt hàng, tổng ~231 triệu)', level=2)
import_data = [
    ('1', 'BXS 100', 'Bánh xe sắt 100', 'bộ', '988', '16.400.800', '992', '16.700.800'),
    ('42', 'QH3.2', 'Que hàn KT 6013', 'kg', '900', '17.263.638', '904', '17.563.638'),
    ('43', 'QH 421 3.2', 'Que hàn 421 3.2', 'kg', '900', '17.345.457', '904', '17.645.457'),
    ('44', 'QH421 2.5', 'Que hàn 421 2.5', 'kg', '800', '16.436.360', '804', '16.736.360'),
    ('50', 'S 6', 'Sắt D6', 'kg', '2.147', '35.640.200', '2.151', '35.940.200'),
    ('51', 'S 8', 'Sắt 8', 'kg', '1.080', '17.820.000', '1.084', '18.120.000'),
    ('76', 'TL', 'Tôn lạnh', 'kg', '2.478,62', '36.165.544', '2.482,62', '36.465.544'),
    ('83', 'X92', 'Xìng A92', 'lít', '110', '2.290.000', '114', '2.590.000'),
    ('89', 'Thephop', 'Thép hộp các loại', 'kg', '146.646,8', '141.124.035', '146.650,8', '144.240.035'),
    ('90', 'Satla', 'Sắt lá các loại', 'kg', '259,7', '3.636.060', '263,7', '3.936.060'),
    ('93', 'Thachcao', 'Thạch cao lagyp mini', 'tấm', '112', '2.290.400', '116', '2.590.400'),
    ('94', 'TOVHMK', 'Thép ống vuông hộp mạ kẽm', 'kg', '564,2', '10.375.638', '568,2', '10.675.638'),
    ('95', 'QHKR3000 - 3.2x350', 'Que hàn KR3000 - 3.2x350', 'kg', '300', '8.290.908', '304', '8.590.908'),
    ('96', 'QHKR3000 - 2.6x350', 'Que hàn KR3000 - 2.6x350', 'kg', '300', '8.481.819', '304', '8.781.819'),
    ('97', 'Thepla', 'Thép lá', 'kg', '933', '14.545.470', '937', '14.845.470'),
    ('98', 'Thepongtron', 'Thép ống trơn các loại', 'kg', '71,3', '1.181.726', '75,3', '1.481.726'),
    ('99', 'SonmauDCC', 'Sơn màu DCC Dd Benzo (20kg)', 'thùng', '5', '3.809.090', '9', '4.109.090'),
    ('86', 'KT10ly', 'Kính trọng 10 ly', 'm2', '4', '300.000', '4', '300.000'),
    ('88', 'Thepvuong', 'Thép vuông các loại', 'kg', '317,9', '5.032.357', '321,9', '5.332.357'),
]

table = doc.add_table(rows=1, cols=8)
table.style = 'Table Grid'
table.cell(0, 0).text = 'STT'
table.cell(0, 1).text = 'Mã VT'
table.cell(0, 2).text = 'Tên vật tư'
table.cell(0, 3).text = 'Đơn vị'
table.cell(0, 4).text = 'Nhập SL'
table.cell(0, 5).text = 'Nhập TT (VNĐ)'
table.cell(0, 6).text = 'Tồn cuối SL'
table.cell(0, 7).text = 'Tồn cuối TT (VNĐ)'

for row_data in import_data:
    row = table.add_row()
    for i, val in enumerate(row_data):
        row.cells[i].text = val

doc.add_paragraph('')

doc.add_heading('5.2. Các mặt hàng không nhập — không xuất (86 mặt hàng)', level=2)
doc.add_paragraph('Các mặt hàng này có tồn đầu kỳ = 4 đơn vị mỗi mặt (trị giá 300.000/mỗi), không nhập, không xuất trong kỳ, chỉ để danh mục theo dõi:')

no_import_data = [
    ('2', 'BXS 120', 'Bánh xe sắt 120', 'bộ', '4', '75.000'),
    ('3', 'CM', 'Cát mịn', 'm3', '4', '75.000'),
    ('4', 'BM', 'Bột màu', 'kg', '4', '75.000'),
    ('5', 'CVHT', 'Cát vàng hạt to', 'm3', '4', '75.000'),
    ('6', 'CVM', 'Cát vàng mịn', 'm3', '4', '75.000'),
    ('7', 'C21D', 'Co 21D', 'cái', '4', '75.000'),
    ('8', 'C45', 'Co 45 90M', 'cái', '4', '75.000'),
    ('9', 'C90', 'Co 90 BM', 'cái', '4', '75.000'),
    ('10', '? 1*2', 'Ống 1*2', 'm3', '4', '75.000'),
    ('11', 'D4*6', 'Ống 4*6', 'm3', '4', '75.000'),
    ('12', '?CP', 'Ống cống phối', 'm3', '4', '75.000'),
    ('13', '?H', 'Ống hắt', 'm3', '4', '75.000'),
    ('14', '?CL', 'Đinh các loại', 'kg', '4', '75.000'),
    ('15', '?d', 'Đinh đũa', 'kg', '4', '75.000'),
    ('16', 'G20*25', 'Gạch 20*25', 'thùng', '4', '75.000'),
    ('17', 'GC 65*10', 'Gạch chữ 65*10', 'viên', '4', '75.000'),
    ('18', 'GM 25*25', 'Gạch men 25*25', 'thùng', '4', '75.000'),
    ('19', 'GM 25*40', 'Gạch men 25*40', 'thùng', '4', '75.000'),
    ('20', 'GM 40*40', 'Gạch men 40*40', 'thùng', '4', '75.000'),
    ('21', 'Gop', 'Gạch ốp', 'thùng', '4', '75.000'),
    ('22', 'GT 4*8', 'Gạch thô 4*8', 'viên', '4', '75.000'),
    ('23', 'G V24 25*40', 'Gạch V24 (25*40)', 'thùng', '4', '75.000'),
    ('24', 'GC', 'Gờ chống', 'm3', '4', '75.000'),
    ('25', 'GVK', 'Gờ ván khuôn', 'm3', '4', '75.000'),
    ('26', 'GVKCT', 'Gờ VK cầu cống tắc', 'm3', '4', '75.000'),
    ('27', 'GVKC', 'Gờ VK chống', 'm3', '4', '75.000'),
    ('28', 'GS', 'Gờng soi', 'cái', '4', '75.000'),
    ('29', 'KB', 'Kém bọc', 'kg', '4', '75.000'),
    ('30', 'KG', 'Kém gai', 'kg', '4', '75.000'),
    ('31', 'KDO 200G', 'Keo dán ống PVC 200g', 'tuýp', '4', '75.000'),
    ('32', 'K5L', 'Kính 5 ly', 'tấm', '4', '75.000'),
    ('33', 'KT4ly', 'Kính tròn 4 ly', 'tấm', '4', '75.000'),
    ('34', 'LB40', 'Lưới B40', 'm2', '4', '75.000'),
    ('35', 'NT', 'Nhôm thanh', 'kg', '4', '75.000'),
    ('36', 'OIN', 'Ống inox', 'kg', '4', '75.000'),
    ('37', 'OuPVC 21', 'Ống uPVC 21x1.6x4', 'm', '4', '75.000'),
    ('38', 'OuPVC 27', 'Ống uPVC 27x1.8x4', 'm', '4', '75.000'),
    ('39', 'OuPVC34*2', 'Ống uPVC 34*2.0 BM', 'm', '4', '75.000'),
    ('40', 'OuPVC42*2.1', 'Ống uPVC 42*2.1', 'm', '4', '75.000'),
    ('41', 'OuPVC90*2.9', 'Ống uPVC 90*2.9BM', 'm', '4', '75.000'),
    ('45', 'QH 6013 4.0', 'Que hàn 6013 4.0', 'kg', '4', '75.000'),
    ('46', 'S 10', 'Sắt D10', 'kg', '4', '75.000'),
    ('47', 'S 12', 'Sắt D12', 'kg', '4', '75.000'),
    ('48', 'S 14', 'Sắt D14', 'kg', '4', '75.000'),
    ('49', 'S 16', 'Sắt D16', 'kg', '4', '75.000'),
    ('52', 'SN', 'Sơn dầu', 'kg', '4', '75.000'),
    ('53', 'SN Matex', 'Sơn nước Matex', 'thùng', '4', '75.000'),
    ('54', 'SN sfast 18l', 'Sơn nước Sfast 18 lít', 'thùng', '4', '75.000'),
    ('55', 'SN sfast 3.8', 'Sơn nước Sfast 3.8 lít', 'lon', '4', '75.000'),
    ('56', 'SN sfast ex 18l', 'Sơn nước Sfast ex 18 lít', 'thùng', '4', '75.000'),
    ('57', 'SN T-16Y', 'Sơn nước T-16Y', 'kg', '4', '75.000'),
    ('58', 'T21D', 'Tê 21° BM', 'cái', '4', '75.000'),
    ('59', 'T27D', 'Tê 27° BM', 'cái', '4', '75.000'),
    ('60', 'T90', 'Tê 90BM', 'cái', '4', '75.000'),
    ('61', 'TTDK<=10', 'Thép DK<=10', 'kg', '4', '75.000'),
    ('62', 'TH', 'Thép hình', 'kg', '4', '75.000'),
    ('63', 'THv50', 'Thép hình V50', 'kg', '4', '75.000'),
    ('64', 'THVMK', 'Thép hộp vuông mạ kẽm', 'kg', '4', '75.000'),
    ('65', 'TKR 304', 'Thép không rơ 304', 'kg', '4', '75.000'),
    ('66', 'TOH', 'Thép ống hộp', 'kg', '4', '75.000'),
    ('67', 'TOHX1.2', 'Thép ống hộp X1x2', 'kg', '4', '75.000'),
    ('68', 'TT', 'Thép tấm', 'kg', '4', '75.000'),
    ('69', 'TT16', 'Thép tấm 16ly', 'kg', '4', '75.000'),
    ('70', 'TT6', 'Thép tấm 6ly', 'kg', '4', '75.000'),
    ('71', 'TT8', 'Thép tấm 8ly', 'kg', '4', '75.000'),
    ('72', 'TT4*6', 'Thép tròn 4*6', 'kg', '4', '75.000'),
    ('73', 'TV', 'Thép ván T12', 'kg', '4', '75.000'),
    ('74', 'TV 60*1.4', 'Thép vuông 60*1.4', 'kg', '4', '75.000'),
    ('75', 'Tha', 'Thuốc hàn', 'kg', '4', '75.000'),
    ('77', 'TMK', 'Tôn mạ kẽm', 'kg', '4', '75.000'),
    ('78', 'TM', 'Tôn màu', 'kg', '4', '75.000'),
    ('79', 'V 27D', 'Van 27° SB 006', 'cái', '4', '75.000'),
    ('80', 'VTX', 'Vít tốc xoay', 'con', '4', '75.000'),
    ('81', 'VCL', 'Vải công long', 'thùng', '4', '75.000'),
    ('82', 'XGT', 'Xà gồ thép', 'kg', '4', '75.000'),
    ('84', 'XMCT', 'Xi măng công thanh', 'tấn', '4', '75.000'),
    ('85', 'XM 40', 'Xi măng PC 40', 'kg', '4', '75.000'),
    ('87', 'Thepv', 'Thép V các loại', 'kg', '4', '75.000'),
    ('91', 'SLG322', 'Sơn lót G322 Mal BenZo (26kg)', 'thùng', '4', '75.000'),
    ('92', 'S8,10,12', 'Thép D8, D10, D12', 'kg', '4', '75.000'),
    ('100', 'KT10ly', 'Kính trọng 10 ly (lặp)', 'm2', '4', '75.000'),
]

table = doc.add_table(rows=1, cols=6)
table.style = 'Table Grid'
table.cell(0, 0).text = 'STT'
table.cell(0, 1).text = 'Mã VT'
table.cell(0, 2).text = 'Tên vật tư'
table.cell(0, 3).text = 'Đơn vị'
table.cell(0, 4).text = 'Tồn đầu cuối'
table.cell(0, 5).text = 'Đơn giá (VNĐ)'

for row_data in no_import_data:
    row = table.add_row()
    for i, val in enumerate(row_data):
        row.cells[i].text = val

doc.add_paragraph('')

# 6. Phân nhóm vật tư
doc.add_heading('6. PHÂN NHÓM VẬT TƯ', level=1)
group_data = [
    ('Thép các loại', '~25', 'Thép hộp, thép tấm, sắt,D6-D16, thép vuông, thép lá, tôn'),
    ('Ống nước nhựa', '~8', 'uPVC, ống inox, cống'),
    ('Que hàn', '~6', 'KT 6013, 421, KR3000, thuốc hàn'),
    ('Sơn các loại', '~7', 'Sơn dầu, sơn nước, sơn lót, sơn màu'),
    ('Gạch, gốm', '~8', 'Gạch men, gạch ốp, gạch thô'),
    ('Kính', '~3', 'Kính 5 ly, kính tròn 4 ly, kính trọng 10 ly'),
    ('Đinh, vít, ốc', '~5', 'Đinh, vít, kẹp'),
    ('Cát, xi măng', '~3', 'Cát mịn, cát vàng, xi măng PC40'),
    ('Thiết bị khác', '~15', 'Bánh xe, Van, lưới B40, thạch cao,...'),
]

table = doc.add_table(rows=1, cols=3)
table.style = 'Table Grid'
table.cell(0, 0).text = 'Nhóm'
table.cell(0, 1).text = 'Số lượng mặt hàng'
table.cell(0, 2).text = 'Ghi chú'

for row_data in group_data:
    row = table.add_row()
    row.cells[0].text = row_data[0]
    row.cells[1].text = row_data[1]
    row.cells[2].text = row_data[2]

doc.add_paragraph('')

# 7. Đánh giá chung
doc.add_heading('7. ĐÁNH GIÁ CHUNG', level=1)
points = [
    'Kỳ báo cáo: Tháng 3/2022, đầu năm tài chính 2022.',
    'Tình trạng kho: Không có xuất hàng — tất cả toàn bộ 99 mặt hàng không xuất trong kỳ. Đây là kho mới thành lập hoặc đầu năm, hàng mới nhập về lưu kho.',
    'Tổng giá trị kho: 260.829.502 VNĐ (~261 triệu).',
    'Nhóm vật tư chủ lực: Stel (thép hộp, sắt, thép tấm, tôn): chiếm ~165 triệu/231 triệu giá trị nhập (~71%).',
    'Số mặt hàng: 99 mặt hàng vật tư, chủ yếu phục vụ thi công xây dựng dân dụng / hạ tầng.',
    'Mẫu kế kho: Standard (kiểu kế kho nhập-xuất-tồn thông dụng của Việt Nam).',
]
for point in points:
    doc.add_paragraph(point, style='List Bullet')

doc.add_paragraph('')
doc.add_paragraph('')
doc.add_paragraph('---')
doc.add_paragraph('')
p = doc.add_paragraph(f'File được tổng hợp từ: "Mẫu 1 - File quản lý kho.xlsx"')
p2 = doc.add_paragraph(f'Ngày tổng hợp: {datetime.datetime.now().strftime("%Y-%m-%d")}')

# ─────────────────────────────────────────────
# Phần 2: Tạo file Excel (.xlsx)
# ─────────────────────────────────────────────

wb = openpyxl.Workbook()

# Styles
header_font = Font(name='Times New Roman', size=11, bold=True)
title_font = Font(name='Times New Roman', size=14, bold=True)
normal_font = Font(name='Times New Roman', size=11)
header_fill = PatternFill(start_color='4472C4', end_color='4472C4', fill_type='solid')
header_font_white = Font(name='Times New Roman', size=11, bold=True, color='FFFFFF')
thin_border = Border(
    left=Side(style='thin'),
    right=Side(style='thin'),
    top=Side(style='thin'),
    bottom=Side(style='thin')
)
center_align = Alignment(horizontal='center', vertical='center', wrap_text=True)
left_align = Alignment(horizontal='left', vertical='center', wrap_text=True)

def style_header(ws, row, cols):
    for c in range(1, cols + 1):
        cell = ws.cell(row=row, column=c)
        cell.font = header_font_white
        cell.fill = header_fill
        cell.alignment = center_align
        cell.border = thin_border

def style_data_row(ws, row, cols, wrap=True):
    for c in range(1, cols + 1):
        cell = ws.cell(row=row, column=c)
        cell.font = normal_font
        cell.alignment = center_align if c > 1 else left_align
        cell.border = thin_border
        if wrap:
            cell.alignment = Alignment(horizontal='center' if c > 1 else 'left', vertical='center', wrap_text=True)

def add_title_to_sheet(ws, title, row=1):
    ws.cell(row=row, column=1, value=title).font = title_font
    ws.merge_cells(start_row=row, start_column=1, end_row=row, end_column=1)

def set_col_widths(ws, widths):
    for i, w in enumerate(widths, 1):
        ws.column_dimensions[get_column_letter(i)].width = w

# Sheet 1: ThongtinDN
ws1 = wb.active
ws1.title = 'ThongtinDN'
add_title_to_sheet(ws1, 'THONG TIN CHUNG DOANH NGHIEP', 5)
ws1.cell(row=6, column=1, value='Ten don vi:').font = header_font
ws1.cell(row=7, column=1, value='Dia chi:').font = header_font
ws1.cell(row=8, column=1, value='MST:').font = header_font
ws1.cell(row=9, column=1, value='Giam doc:').font = header_font
ws1.cell(row=10, column=1, value='Ke toan:').font = header_font
ws1.cell(row=11, column=1, value='Yeu cau vat tu:').font = header_font
ws1.cell(row=12, column=1, value='Nam tai chinh:').font = header_font
ws1.cell(row=12, column=2, value='2022')
ws1.cell(row=13, column=1, value='Thang:').font = header_font
ws1.cell(row=13, column=2, value='3')
ws1.cell(row=14, column=1, value='Tu ngay:').font = header_font
ws1.cell(row=14, column=2, value='01/03/2022')
ws1.cell(row=15, column=1, value='Den ngay:').font = header_font
ws1.cell(row=15, column=2, value='31/03/2022')
ws1.cell(row=16, column=1, value='Benh Duong, Ngay 31 thang 3 nam 2022').font = Font(name='Times New Roman', size=12, bold=True)
set_col_widths(ws1, [25, 20, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5])

# Sheet 2: Tong hop
ws2 = wb.create_sheet('Tonghop')
add_title_to_sheet(ws2, 'BANG TONG HOP VAT TU NHAP XUAN TAN', 1)
ws2.cell(row=2, column=1, value='Tu ngay 01/03/2022 den 31/03/2022').font = Font(name='Times New Roman', size=12, italic=True)
ws2.merge_cells(start_row=2, start_column=1, end_row=2, end_column=8)

# Header
row = 4
headers = ['STT', 'Ma VT', 'Ten vat tu', 'Don vi', 'Ton dau ki - SL', 'Ton dau ki - TT',
           'Nhap trong ky - SL', 'Nhap trong ky - TT',
           'Xuat trong ky - SL', 'Xuat trong ky - TT',
           'Ton cuoi ki - SL', 'Ton cuoi ki - TT']
for c, h in enumerate(headers, 1):
    ws2.cell(row=row, column=c, value=h)
style_header(ws2, row, len(headers))

# Data rows
import_data = [
    ('1', 'BXS 100', 'Banh xe sat 100', 'bo', '4', '300000', '988', '16400800', '0', '0', '992', '16700800'),
    ('2', 'BXS 120', 'Banh xe sat 120', 'bo', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('3', 'CM', 'Cat min', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('4', 'BM', 'Bot mau', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('5', 'CVHT', 'Cat vang hat to', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('6', 'CVM', 'Cat vang min', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('7', 'C21D', 'Co 21D', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('8', 'C45', 'Co 45 90M', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('9', 'C90', 'Co 90 BM', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('10', 'O 1*2', 'Ong 1*2', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('11', 'D4*6', 'Ong 4*6', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('12', 'OCP', 'Ong cong phoi', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('13', 'OH', 'Ong hat', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('14', 'OCL', 'Dinh cac loai', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('15', 'Od', 'Dinh dua', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('16', 'G20*25', 'Gach 20*25', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('17', 'GC 65*10', 'Gach chu 65*10', 'vien', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('18', 'GM 25*25', 'Gach men 25*25', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('19', 'GM 25*40', 'Gach men 25*40', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('20', 'GM 40*40', 'Gach men 40*40', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('21', 'Gop', 'Gach op', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('22', 'GT 4*8', 'Gach tho 4*8', 'vien', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('23', 'G V24 25*40', 'Gach V24 (25*40)', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('24', 'GC', 'Go chong', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('25', 'GVK', 'Go van khuon', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('26', 'GVKCT', 'Go VK cau cong tac', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('27', 'GVKC', 'Go VK chong', 'm3', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('28', 'GS', 'Gong soi', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('29', 'KB', 'Kem buoc', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('30', 'KG', 'Kem gai', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('31', 'KDO 200G', 'Keo dan ong PVC 200g', 'tuy', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('32', 'K5L', 'Kinh 5 ly', 'tam', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('33', 'KT4ly', 'Kinh tro 4 ly', 'tam', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('34', 'LB40', 'Loi B40', 'm2', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('35', 'NT', 'Nhom thanh', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('36', 'OIN', 'Ong inox', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('37', 'OuPVC 21', 'Ong uPVC 21x1.6x4', 'm', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('38', 'OuPVC 27', 'Ong uPVC 27x1.8x4', 'm', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('39', 'OuPVC34*2', 'Ong uPVC 34*2.0 BM', 'm', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('40', 'OuPVC42*2.1', 'Ong uPVC 42*2.1', 'm', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('41', 'OuPVC90*2.9', 'Ong uPVC 90*2.9BM', 'm', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('42', 'QH3.2', 'Que han KT 6013', 'kg', '4', '300000', '900', '17263638', '0', '0', '904', '17563638'),
    ('43', 'QH 421 3.2', 'Que han 421 3.2', 'kg', '4', '300000', '900', '17345457', '0', '0', '904', '17645457'),
    ('44', 'QH421 2.5', 'Que han 421 2.5', 'kg', '4', '300000', '800', '16436360', '0', '0', '804', '16736360'),
    ('45', 'QH 6013 4.0', 'Que han 6013 4.0', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('46', 'S 10', 'Sat D10', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('47', 'S 12', 'Sat D12', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('48', 'S 14', 'Sat D14', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('49', 'S 16', 'Sat D16', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('50', 'S 6', 'Sat D6', 'kg', '4', '300000', '2147', '35640200', '0', '0', '2151', '35940200'),
    ('51', 'S 8', 'Sat 8', 'kg', '4', '300000', '1080', '17820000', '0', '0', '1084', '18120000'),
    ('52', 'SN', 'Son dau', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('53', 'SN Matex', 'Son nuoc Matex', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('54', 'SN sfast 18l', 'Son nuoc Sfast 18 lit', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('55', 'SN sfast 3.8', 'Son nuoc Sfast 3.8 lit', 'lon', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('56', 'SN sfast ex 18l', 'Son nuoc Sfast ex 18 lit', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('57', 'SN T-16Y', 'Son nuoc T-16Y', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('58', 'T21D', 'Te 21 BM', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('59', 'T27D', 'Te 27 BM', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('60', 'T90', 'Te 90BM', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('61', 'TTDK<=10', 'Thép DK<=10', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('62', 'TH', 'Thép hình', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('63', 'THv50', 'Thép hình V50', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('64', 'THVMK', 'Thép hộp vuông mạ kẽm', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('65', 'TKR 304', 'Thép không gỉ 304', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('66', 'TOH', 'Thép ống hộp', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('67', 'TOHX1.2', 'Thép ống hộp X1x2', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('68', 'TT', 'Thép tấm', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('69', 'TT16', 'Thép tấm 16ly', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('70', 'TT6', 'Thép tấm 6ly', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('71', 'TT8', 'Thép tấm 8ly', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('72', 'TT4*6', 'Thép tròn 4*6', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('73', 'TV', 'Thép ván T12', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('74', 'TV 60*1.4', 'Thép vuông 60*1.4', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('75', 'Tha', 'Thuốc hàn', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('76', 'TL', 'Tôn lạnh', 'kg', '4', '300000', '2478.62', '36165544', '0', '0', '2482.62', '36465544'),
    ('77', 'TMK', 'Tôn mạ kẽm', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('78', 'TM', 'Tôn màu', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('79', 'V 27D', 'Van 27 SB 006', 'cai', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('80', 'VTX', 'Vit toc xoay', 'con', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('81', 'VCL', 'Vai cong long', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('82', 'XGT', 'Xa go thep', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('83', 'X92', 'Xing A92', 'lit', '4', '300000', '110', '2290000', '0', '0', '114', '2590000'),
    ('84', 'XMCT', 'Xi mang cong thanh', 'tan', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('85', 'XM 40', 'Xi mang PC 40', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('86', 'KT10ly', 'Kinh trong 10 ly', 'm2', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('87', 'Thepv', 'Thép V các loại', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('88', 'Thepvuong', 'Thép vuông các loại', 'kg', '4', '300000', '317.9', '5032357', '0', '0', '321.9', '5332357'),
    ('89', 'Thephop', 'Thép hộp các loại', 'kg', '4', '300000', '146646.8', '14124035', '0', '0', '146650.8', '14424035'),
    ('90', 'Satla', 'Sắt lá các loại', 'kg', '4', '300000', '259.7', '3636060', '0', '0', '263.7', '3936060'),
    ('91', 'SLG322', 'Sơn lót G322 Mal BenZo (26kg)', 'thung', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('92', 'S8,10,12', 'Thép D8, D10, D12', 'kg', '4', '300000', '0', '0', '0', '0', '4', '300000'),
    ('93', 'Thachcao', 'Thạch cao lagyp mini (605x1210x8)', 'tam', '4', '300000', '112', '2290400', '0', '0', '116', '2590400'),
    ('94', 'TOVHMK', 'Thép ống vuông hộp mạ kẽm', 'kg', '4', '300000', '564.2', '10375638', '0', '0', '568.2', '10675638'),
    ('95', 'QHKR3000 - 3.2x350', 'Que hàn KR3000 - 3.2x350', 'kg', '4', '300000', '300', '8290908', '0', '0', '304', '8590908'),
    ('96', 'QHKR3000 - 2.6x350', 'Que hàn KR3000 - 2.6x350', 'kg', '4', '300000', '300', '8481819', '0', '0', '304', '8781819'),
    ('97', 'Thepla', 'Thép lá', 'kg', '4', '300000', '933', '14545470', '0', '0', '937', '14845470'),
    ('98', 'Thepongtron', 'Thép ống trơn các loại', 'kg', '4', '300000', '71.3', '1181726', '0', '0', '75.3', '1481726'),
    ('99', 'SonmauDCC', 'Sơn màu DCC Dd Benzo (20kg)', 'thung', '4', '300000', '5', '3809090', '0', '0', '9', '4109090'),
]

for i, row_data in enumerate(import_data, 5):
    for c, val in enumerate(row_data, 1):
        ws2.cell(row=row+i-4, column=c, value=val)
    style_data_row(ws2, row+i-4, len(row_data))

# Total row
total_row = row + len(import_data) + 1
ws2.cell(row=total_row, column=3, value='Tong cộng:').font = header_font
ws2.cell(row=total_row, column=5, value='29700000')
ws2.cell(row=total_row, column=7, value='231129502')
ws2.cell(row=total_row, column=9, value='0')
ws2.cell(row=total_row, column=11, value='260829502')
style_data_row(ws2, total_row, len(headers))
for c in range(1, len(headers) + 1):
    ws2.cell(row=total_row, column=c).font = Font(name='Times New Roman', size=11, bold=True)

# Sheet 3: Danh muc
ws3 = wb.create_sheet('Danh mục')
add_title_to_sheet(ws3, 'DANH MUC VAT TU', 1)

headers_dm = ['STT', 'Ma VT', 'Ten vat tu', 'Don vi', 'Ton dau ki SL',
              'Nhap trong ky SL', 'Xuat trong ky SL', 'Ton cuoi ki SL',
              'Don gia xuat BQGQ (VNĐ)']
row = 3
for c, h in enumerate(headers_dm, 1):
    ws3.cell(row=row, column=c, value=h)
style_header(ws3, row, len(headers_dm))

for i, row_data in enumerate(import_data, row + 1):
    # Convert to: STT, Ma VT, Ten vat tu, Don vi, Ton dau ki SL, Nhap trong ky SL, Xuat trong ky SL, Ton cuoi ki SL, Don gia xuat
    data = [row_data[0], row_data[1], row_data[2], row_data[3], row_data[4], row_data[6], row_data[8], row_data[10]]
    # Add last column: approximate unit price
    try:
        if row_data[6] != '0' and row_data[6] is not None:
            unit_price = int(row_data[7]) / int(row_data[6])
            data.append(f'{unit_price:,.2f}')
        else:
            data.append('N/A')
    except:
        data.append('N/A')
    for c, val in enumerate(data, 1):
        ws3.cell(row=row+i-row, column=c, value=val)
    style_data_row(ws3, row+i-row, len(headers_dm))

set_col_widths(ws2, [8, 12, 30, 8, 12, 15, 12, 15, 12, 15, 12, 15, 8, 8, 8])

# Save
wb.save('file-quan-ly-kho-tong-hop.xlsx')
print("[OK] Da tao: file-quan-ly-kho-tong-hop.xlsx")

# Save docx
doc.save('file-quan-ly-kho-tong-hop.docx')
print("[OK] Da tao: file-quan-ly-kho-tong-hop.docx")
