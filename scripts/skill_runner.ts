import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "229",
  "slug": "fin-breakeven-cvp-sensitivity",
  "title": "Phân tích Điểm hòa vốn (Break-Even) và độ nhạy giá-sản lượng-chi phí",
  "description": "Tính toán điểm hòa vốn (Break-Even Point) theo sản lượng và doanh thu cho doanh nghiệp đơn sản phẩm hoặc đa sản phẩm, kết hợp phân tích CVP (Chi phí - Sản lượng - Lợi nhuận) và ma trận độ nhạy.",
  "category": "Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Tổng định phí (Fixed Costs)",
      "detail": "Tiền thuê mặt bằng, lương cứng quản lý, khấu hao TSCĐ, chi phí cố định văn phòng, lãi vay cố định theo kỳ."
    },
    {
      "field": "Giá bán đơn vị (Selling Price)",
      "detail": "Đơn giá bán thuần (chưa gồm VAT, đã trừ chiết khấu thương mại bình quân) của từng dòng sản phẩm."
    },
    {
      "field": "Biến phí đơn vị (Variable Cost)",
      "detail": "Giá vốn nhập hàng/nguyên vật liệu, bao bì, vận chuyển, hoa hồng bán hàng, phí thanh toán trên 1 đơn vị."
    },
    {
      "field": "Cơ cấu doanh thu (Sales Mix)",
      "detail": "Tỷ trọng đóng góp của từng nhóm sản phẩm/dịch vụ nếu doanh nghiệp kinh doanh đa mặt hàng."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Phân tách chính xác Định phí và Biến phí theo kỳ",
      "actions": [
        "Rà soát toàn bộ bảng chi phí để tách rạch ròi Định phí (không đổi theo sản lượng trong phạm vi phù hợp) và Biến phí (tỷ lệ thuận với sản lượng).",
        "Xử lý các chi phí hỗn hợp (Semi-variable như điện sản xuất, lương có thưởng doanh số) bằng cách tách phần cố định và phần biến đổi."
      ]
    },
    {
      "stepTitle": "Tính Số dư đảm phí (Contribution Margin) đơn vị và tỷ lệ",
      "actions": [
        "Tính Số dư đảm phí đơn vị = Giá bán đơn vị - Biến phí đơn vị cho từng sản phẩm chủ lực.",
        "Nếu có nhiều sản phẩm, tính Tỷ lệ số dư đảm phí bình quân gia quyền theo tỷ trọng doanh thu (Sales Mix)."
      ]
    },
    {
      "stepTitle": "Xác định Điểm hòa vốn (BEP) và Biên an toàn (Margin of Safety)",
      "actions": [
        "Tính Sản lượng hòa vốn và Doanh thu hòa vốn theo tháng/năm, đồng thời tính sản lượng cần thiết để đạt Lợi nhuận mục tiêu trước thuế.",
        "Tính Biên an toàn (Margin of Safety) để biết doanh thu hiện tại có thể sụt giảm tối đa bao nhiêu % trước khi chạm ngưỡng lỗ."
      ]
    },
    {
      "stepTitle": "Thiết lập Ma trận độ nhạy 2 chiều (Sensitivity Matrix)",
      "actions": [
        "Xây dựng bảng độ nhạy thể hiện sự thay đổi của Lợi nhuận và Điểm hòa vốn khi Giá bán thay đổi (-10% đến +10%) và Sản lượng hoặc Biến phí thay đổi.",
        "Kiểm tra đòn bẩy hoạt động (Operating Leverage) để đánh giá mức độ rủi ro khi định phí chiếm tỷ trọng cao."
      ]
    },
    {
      "stepTitle": "Đề xuất ngưỡng vận hành và phương án tối ưu",
      "actions": [
        "Quy đổi điểm hòa vốn thành chỉ tiêu vận hành hằng ngày (ví dụ: số khách/ngày hoặc số đơn/ngày tại mỗi điểm bán).",
        "Đề xuất giải pháp hạ điểm hòa vốn: chuyển một phần định phí sang biến phí, điều chỉnh cơ cấu sản phẩm biên cao."
      ]
    }
  ],
  "rules": [
    "Số dư đảm phí đơn vị (CM) = Giá bán đơn vị (P) - Biến phí đơn vị (V).",
    "Tỷ lệ số dư đảm phí (CM Ratio) = (Giá bán - Biến phí) / Giá bán.",
    "Sản lượng hòa vốn (BEP Units) = Tổng Định phí (F) / Số dư đảm phí đơn vị (CM).",
    "Doanh thu hòa vốn (BEP Revenue) = Tổng Định phí (F) / Tỷ lệ số dư đảm phí (CM Ratio).",
    "Biên an toàn (%) = (Doanh thu thực tế hoặc dự kiến - Doanh thu hòa vốn) / Doanh thu thực tế hoặc dự kiến."
  ],
  "pitfalls": [
    "Gộp nhầm khấu hao hoặc lương nhân viên bán hàng hưởng hoa hồng sai nhóm, làm sai lệch hoàn toàn BEP.",
    "Giả định đơn giá bán và định phí đứng yên mãi khi sản lượng tăng vọt (bỏ qua định phí bậc thang khi phải thuê thêm kho/máy).",
    "Giảm giá bán 10% để kích cầu mà không tính trước cần phải tăng sản lượng bao nhiêu % mới giữ nguyên được tổng lợi nhuận."
  ],
  "checklist": [
    "Bảng tính Điểm hòa vốn (Break-Even Model) cho từng sản phẩm và hợp nhất toàn doanh nghiệp.",
    "Biểu đồ CVP (Đường Tổng doanh thu cắt đường Tổng chi phí) thể hiện rõ vùng Lỗ và vùng Lãi.",
    "Ma trận phân tích độ nhạy Giá bán - Sản lượng - Chi phí (Sensitivity Table).",
    "Bảng chỉ tiêu KPI hòa vốn quy đổi theo ngày/tuần cho bộ phận kinh doanh hoặc quản lý cửa hàng."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
