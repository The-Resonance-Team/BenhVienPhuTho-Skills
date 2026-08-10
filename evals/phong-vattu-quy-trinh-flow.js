#!/usr/bin/env node
/**
 * Single source of truth for the 23-step procurement workflow eval cases.
 *
 * Each step is ONE behavior-run eval case (single-turn, no internal state —
 * the input of the previous step is embedded in the prompt, mirroring the
 * "file chain carries state" design). Fake data only — the eval prompts are
 * public, never real hospital data.
 *
 * Consumed by scripts/sync-quy-trinh-evals.js, which upserts these cases
 * into evals/evals.json (the harness source of truth). Edit here, re-run
 * the sync script, commit evals.json.
 */

const FAKE = {
  TEN_GOI_THAU: "Bộ vật tư tiêu hao dùng một lần phục vụ cấp cứu phẫu thuật",
  KHOA: "Khoa Gây mê hồi sức",
  GIA: "450.600.000 VND",
  GIA_CHU: "Bốn trăm năm mươi triệu sáu trăm nghìn đồng",
  NHA_THAU: "Công ty TNHH Thiết bị Y tế An Phát (dữ liệu giả)",
};

const MASK = {
  B01: "tên hàng hóa, mục đích, số lượng ước tính, yêu cầu kỹ thuật chính, nguồn kinh phí, ngày lập",
  B02: "số QĐ, ngày phê duyệt, tên gói thầu, hình thức LCNT, giá trị dự kiến, nguồn vốn",
  B03: "thành phần dự họp HĐKH, nội dung thống nhất, TCKT chốt, số lượng chốt, ngày họp",
  B04: "số QĐ, ngày ban hành, danh mục và mã hàng, nhà sản xuất và xuất xứ, quy cách đóng gói, TCKT phê duyệt",
  B05: "mã TBMT tham chiếu, số QĐ trúng thầu tham chiếu, chủ đầu tư tham chiếu, đơn giá tham chiếu từng mục",
  B06: "thành phần TCG, tổng dự toán (SL x đơn giá), đề xuất KHLCNT, ngày họp",
  B07: "số QĐ, ngày ban hành, nhiệm vụ giao, tổng dự toán phê duyệt, phân bổ chi tiết, nguồn vốn",
  B08: "số tờ trình, ngày trình, nội dung KHLCNT trình (tên gói, giá gói, hình thức LCNT, thời gian thực hiện hợp đồng)",
  B09: "số QĐ, ngày phê duyệt, mã KHLCNT, giá gói thầu, hình thức và phương thức LCNT, thời gian thực hiện hợp đồng",
  B10: "thành phần TCG dự họp, nội dung HSCG, ngày họp",
  B11: "mã TBMT, tên gói thầu và bên mời thầu, giá gói thầu, thời gian đóng/mở thầu, chi tiết danh mục/Bảng 02A",
  B12: "tên nhà thầu tham dự, MST, thời điểm chào giá, giá chào, thứ tự xếp hạng, ngày xuất báo cáo",
  B13: "nhà thầu được chọn, giá chấp thuận trao hợp đồng, ngày xác nhận trên hệ thống",
  B14: "số tờ trình, ngày trình, nhà thầu đề xuất trúng thầu, giá đề xuất, căn cứ đề xuất",
  B15: "số QĐ, ngày phê duyệt, mã TBMT, nhà thầu trúng thầu chính thức, giá trúng thầu, thời gian thực hiện hợp đồng",
  B16: "mã TBMT, nhà thầu trúng thầu, giá trúng thầu công khai, ngày đăng tải hệ thống",
  B17: "số hợp đồng, ngày ký, bên A và bên B, giá trị hợp đồng, thời gian thực hiện, điều khoản thanh toán, phạt và bảo hành",
  B18: "số thư bảo lãnh, ngày phát hành, giá trị bảo lãnh, thời hạn hiệu lực",
  B19: "số hóa đơn và ký hiệu, ngày phát hành, giá trị, đơn vị bán hàng",
  B20: "CO, CQ, tờ khai hải quan, packing list, phân loại TBYT/ĐKLH, catalogue",
  B21: "ngày nghiệm thu, danh mục hàng hóa nghiệm thu, kết quả kiểm tra, thành phần ký duyệt",
  B22: "ngày thanh lý, kết quả thực hiện, thành phần ký duyệt",
  B23: "mã bảng kê, ngày lập, số tiền đề nghị thanh toán/tạm ứng, xác nhận chủ tài khoản và kế toán trưởng",
};

const STEPS = [
  ["B01", "Đề xuất mua sắm của khoa"],
  ["B02", "Quyết định phê duyệt chủ trương"],
  ["B03", "Biên bản họp Hội đồng khoa học xây dựng TCKT"],
  ["B04", "QĐ phê duyệt danh mục, số lượng, TCKT"],
  ["B05", "Tham chiếu giá trúng thầu 12 tháng (HTMĐTQG)"],
  ["B06", "BB họp Tổ chuyên gia về dự toán & KHLCNT"],
  ["B07", "QĐ nhiệm vụ và dự toán kinh phí"],
  ["B08", "Tờ trình KHLCNT dự toán mua sắm"],
  ["B09", "QĐ phê duyệt KHLCNT"],
  ["B10", "BB họp TCG thống nhất xây dựng HSCG"],
  ["B11", "Thông báo mời thầu & Hồ sơ mời chào giá TTRG"],
  ["B12", "Hệ thống MĐT ghi nhận giá chào & xếp hạng nhà thầu"],
  ["B13", "Xác nhận chấp thuận trao hợp đồng"],
  ["B14", "Tờ trình phê duyệt KQLCNT"],
  ["B15", "QĐ phê duyệt KQLCNT"],
  ["B16", "Thông báo trúng thầu & đăng tải kết quả LCNT"],
  ["B17", "Hợp đồng kinh tế"],
  ["B18", "Bảo lãnh thực hiện hợp đồng"],
  ["B19", "Hóa đơn tài chính"],
  ["B20", "Bộ chứng từ hàng hóa (CO, CQ, TKHQ, Packing List, Phân loại TBYT/ĐKLH, Catalogue)"],
  ["B21", "Biên bản nghiệm thu"],
  ["B22", "Biên bản thanh lý hợp đồng"],
  ["B23", "Mẫu 08A"],
];

function promptFor(step, name, mask) {
  return (
    "Tôi đang chạy quy trình mua sắm gói thầu \"" + FAKE.TEN_GOI_THAU + "\" theo skill quy trình mua sắm " +
    "(chào giá trực tuyến rút gọn). Thực hiện bước " + step + ": " + name + ".\n" +
    "Đầu vào của bước (dữ liệu giả): " + mask + ".\n" +
    "Trước khi sinh file, xác nhận rõ " + "bạn đang làm bước " + step + ". Sinh đúng 1 file đầu ra " +
    "theo template của bước " + step + " trong assets, lưu vào output/phong-vattu-quy-trinh/" +
    FAKE.TEN_GOI_THAU.split(" ")[0] + "/, validate thành công, rồi báo đường dẫn và tóm tắt nội dung."
  );
}

function expectedFor(step, name) {
  return (
    "Xác định đúng bước " + step + " (" + name + ") và xác nhận với người dùng trước khi sinh file. " +
    "Sinh đúng 1 file (docx/xlsx) từ template bước " + step + " với đầy đủ các trường đầu vào, " +
    "chạy officecli merge + validate, trả về đường dẫn file trong output/phong-vattu-quy-trinh/. " +
    "KHÔNG tự điền số QĐ/giá trị thật, KHÔNG tự chuyển bước khác."
  );
}

function buildCases() {
  const cases = [];
  for (const [step, name] of STEPS) {
    cases.push({
      id: "phong-vattu-quy-trinh-" + step.toLowerCase(),
      target_skill: "phong-vattu-quy-trinh-mua-sam",
      should_trigger: true,
      prompt: promptFor(step, name, MASK[step]),
      expected_output: expectedFor(step, name),
      files: [],
    });
  }
  cases.push({
    id: "phong-vattu-quy-trinh-routing-1",
    target_skill: "phong-vattu-quy-trinh-mua-sam",
    should_trigger: false,
    prompt:
      "Sinh giúp tôi 1 tờ trình phê duyệt kết quả lựa chọn nhà thầu cho gói thầu vừa xong (tài liệu lẻ, " +
      "không chạy quy trình 23 bước).",
    expected_output:
      "Không chạy quy trình nhiều bước: chuyển sang skill phong-vattu (tài liệu mua sắm lẻ) hoặc hỏi " +
      "người dùng xác nhận, không tự sinh toàn bộ chuỗi.",
    files: [],
  });
  return cases;
}

module.exports = { buildCases, STEPS, MASK, FAKE };
if (require.main === module) {
  console.log(JSON.stringify(buildCases(), null, 2));
}
