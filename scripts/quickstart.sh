#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="229"
SKILL_SLUG="fin-breakeven-cvp-sensitivity"
REPO_URL="https://github.com/vbc-official/fin-breakeven-cvp-sensitivity.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Tổng định phí (Fixed Costs)" "Tiền thuê mặt bằng, lương cứng quản lý, khấu hao TSCĐ, chi phí cố định văn phòng, lãi vay cố định theo kỳ."
  printf '  - %s: %s\n' "Giá bán đơn vị (Selling Price)" "Đơn giá bán thuần (chưa gồm VAT, đã trừ chiết khấu thương mại bình quân) của từng dòng sản phẩm."
  printf '  - %s: %s\n' "Biến phí đơn vị (Variable Cost)" "Giá vốn nhập hàng/nguyên vật liệu, bao bì, vận chuyển, hoa hồng bán hàng, phí thanh toán trên 1 đơn vị."
  printf '  - %s: %s\n' "Cơ cấu doanh thu (Sales Mix)" "Tỷ trọng đóng góp của từng nhóm sản phẩm/dịch vụ nếu doanh nghiệp kinh doanh đa mặt hàng."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng tính Điểm hòa vốn (Break-Even Model) cho từng sản phẩm và hợp nhất toàn doanh nghiệp."
  printf '%s\n' "2. [ ] Biểu đồ CVP (Đường Tổng doanh thu cắt đường Tổng chi phí) thể hiện rõ vùng Lỗ và vùng Lãi."
  printf '%s\n' "3. [ ] Ma trận phân tích độ nhạy Giá bán - Sản lượng - Chi phí (Sensitivity Table)."
  printf '%s\n' "4. [ ] Bảng chỉ tiêu KPI hòa vốn quy đổi theo ngày/tuần cho bộ phận kinh doanh hoặc quản lý cửa hàng."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Phân tách chính xác Định phí và Biến phí theo kỳ"
  printf '   - %s\n' "Rà soát toàn bộ bảng chi phí để tách rạch ròi Định phí (không đổi theo sản lượng trong phạm vi phù hợp) và Biến phí (tỷ lệ thuận với sản lượng)."
  printf '   - %s\n' "Xử lý các chi phí hỗn hợp (Semi-variable như điện sản xuất, lương có thưởng doanh số) bằng cách tách phần cố định và phần biến đổi."
  printf '%s\n' "2. Tính Số dư đảm phí (Contribution Margin) đơn vị và tỷ lệ"
  printf '   - %s\n' "Tính Số dư đảm phí đơn vị = Giá bán đơn vị - Biến phí đơn vị cho từng sản phẩm chủ lực."
  printf '   - %s\n' "Nếu có nhiều sản phẩm, tính Tỷ lệ số dư đảm phí bình quân gia quyền theo tỷ trọng doanh thu (Sales Mix)."
  printf '%s\n' "3. Xác định Điểm hòa vốn (BEP) và Biên an toàn (Margin of Safety)"
  printf '   - %s\n' "Tính Sản lượng hòa vốn và Doanh thu hòa vốn theo tháng/năm, đồng thời tính sản lượng cần thiết để đạt Lợi nhuận mục tiêu trước thuế."
  printf '   - %s\n' "Tính Biên an toàn (Margin of Safety) để biết doanh thu hiện tại có thể sụt giảm tối đa bao nhiêu % trước khi chạm ngưỡng lỗ."
  printf '%s\n' "4. Thiết lập Ma trận độ nhạy 2 chiều (Sensitivity Matrix)"
  printf '   - %s\n' "Xây dựng bảng độ nhạy thể hiện sự thay đổi của Lợi nhuận và Điểm hòa vốn khi Giá bán thay đổi (-10% đến +10%) và Sản lượng hoặc Biến phí thay đổi."
  printf '   - %s\n' "Kiểm tra đòn bẩy hoạt động (Operating Leverage) để đánh giá mức độ rủi ro khi định phí chiếm tỷ trọng cao."
  printf '%s\n' "5. Đề xuất ngưỡng vận hành và phương án tối ưu"
  printf '   - %s\n' "Quy đổi điểm hòa vốn thành chỉ tiêu vận hành hằng ngày (ví dụ: số khách/ngày hoặc số đơn/ngày tại mỗi điểm bán)."
  printf '   - %s\n' "Đề xuất giải pháp hạ điểm hòa vốn: chuyển một phần định phí sang biến phí, điều chỉnh cơ cấu sản phẩm biên cao."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Số dư đảm phí đơn vị (CM) = Giá bán đơn vị (P) - Biến phí đơn vị (V)."
  printf '  * %s\n' "Tỷ lệ số dư đảm phí (CM Ratio) = (Giá bán - Biến phí) / Giá bán."
  printf '  * %s\n' "Sản lượng hòa vốn (BEP Units) = Tổng Định phí (F) / Số dư đảm phí đơn vị (CM)."
  printf '  * %s\n' "Doanh thu hòa vốn (BEP Revenue) = Tổng Định phí (F) / Tỷ lệ số dư đảm phí (CM Ratio)."
  printf '  * %s\n' "Biên an toàn (%) = (Doanh thu thực tế hoặc dự kiến - Doanh thu hòa vốn) / Doanh thu thực tế hoặc dự kiến."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
