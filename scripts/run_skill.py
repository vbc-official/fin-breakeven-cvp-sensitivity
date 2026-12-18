#!/usr/bin/env python3
"""Python runner and input validator for fin-breakeven-cvp-sensitivity."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
