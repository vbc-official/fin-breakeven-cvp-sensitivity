---
name: fin-breakeven-cvp-sensitivity
description: >-
  Kích hoạt khi: Doanh nghiệp chuẩn bị tung sản phẩm mới, mở cửa hàng/chi nhánh mới hoặc đầu tư dây chuyền sản xuất mới. Tính toán điểm hòa vốn (Break-Even Point) theo sản lượng và doanh thu cho doanh nghiệp đơn sản phẩm hoặc đa sản phẩm, kết hợp phân tích CVP (Chi phí - Sản lượng - Lợi nhuận) và ma trận độ nhạy. Đầu ra: Bảng tính Điểm hòa vốn (Break-Even Model) cho từng sản phẩm và hợp nhất toàn doanh nghiệp.
---

# Phân tích Điểm hòa vốn (Break-Even) và độ nhạy giá-sản lượng-chi phí

> **Nhóm chuyên môn:** Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn | **Repository:** `vbc-official/fin-breakeven-cvp-sensitivity`

## 1. Khi nào kích hoạt
- Doanh nghiệp chuẩn bị tung sản phẩm mới, mở cửa hàng/chi nhánh mới hoặc đầu tư dây chuyền sản xuất mới.
- Cần đánh giá tác động của việc giảm giá bán khuyến mãi hoặc tăng chi phí cố định (thuê mặt bằng, tuyển thêm nhân sự) đến ngưỡng hòa vốn.
- Ban giám đốc muốn biết cần bán tối thiểu bao nhiêu đơn hàng mỗi tháng để không lỗ và đạt mục tiêu lợi nhuận kỳ vọng.

## 2. Căn cứ pháp lý & Chuẩn nghiệp vụ
- Lý thuyết kế toán quản trị phân tích Chi phí - Sản lượng - Lợi nhuận (Cost-Volume-Profit Analysis).
- Chuẩn mực phân tách Định phí (Fixed Costs) và Biến phí (Variable Costs) phục vụ ra quyết định ngắn hạn.
- Phương pháp phân bổ điểm hòa vốn đa sản phẩm theo cơ cấu doanh thu bình quân gia quyền (Weighted Average Contribution Margin).

## 3. Dữ liệu đầu vào cần thu thập
| Thông tin cần có | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Tổng định phí (Fixed Costs)** | Tiền thuê mặt bằng, lương cứng quản lý, khấu hao TSCĐ, chi phí cố định văn phòng, lãi vay cố định theo kỳ. |
| **Giá bán đơn vị (Selling Price)** | Đơn giá bán thuần (chưa gồm VAT, đã trừ chiết khấu thương mại bình quân) của từng dòng sản phẩm. |
| **Biến phí đơn vị (Variable Cost)** | Giá vốn nhập hàng/nguyên vật liệu, bao bì, vận chuyển, hoa hồng bán hàng, phí thanh toán trên 1 đơn vị. |
| **Cơ cấu doanh thu (Sales Mix)** | Tỷ trọng đóng góp của từng nhóm sản phẩm/dịch vụ nếu doanh nghiệp kinh doanh đa mặt hàng. |

## 4. Quy trình thực hiện từng bước
### Bước 1: Phân tách chính xác Định phí và Biến phí theo kỳ
  - Rà soát toàn bộ bảng chi phí để tách rạch ròi Định phí (không đổi theo sản lượng trong phạm vi phù hợp) và Biến phí (tỷ lệ thuận với sản lượng).
  - Xử lý các chi phí hỗn hợp (Semi-variable như điện sản xuất, lương có thưởng doanh số) bằng cách tách phần cố định và phần biến đổi.

### Bước 2: Tính Số dư đảm phí (Contribution Margin) đơn vị và tỷ lệ
  - Tính Số dư đảm phí đơn vị = Giá bán đơn vị - Biến phí đơn vị cho từng sản phẩm chủ lực.
  - Nếu có nhiều sản phẩm, tính Tỷ lệ số dư đảm phí bình quân gia quyền theo tỷ trọng doanh thu (Sales Mix).

### Bước 3: Xác định Điểm hòa vốn (BEP) và Biên an toàn (Margin of Safety)
  - Tính Sản lượng hòa vốn và Doanh thu hòa vốn theo tháng/năm, đồng thời tính sản lượng cần thiết để đạt Lợi nhuận mục tiêu trước thuế.
  - Tính Biên an toàn (Margin of Safety) để biết doanh thu hiện tại có thể sụt giảm tối đa bao nhiêu % trước khi chạm ngưỡng lỗ.

### Bước 4: Thiết lập Ma trận độ nhạy 2 chiều (Sensitivity Matrix)
  - Xây dựng bảng độ nhạy thể hiện sự thay đổi của Lợi nhuận và Điểm hòa vốn khi Giá bán thay đổi (-10% đến +10%) và Sản lượng hoặc Biến phí thay đổi.
  - Kiểm tra đòn bẩy hoạt động (Operating Leverage) để đánh giá mức độ rủi ro khi định phí chiếm tỷ trọng cao.

### Bước 5: Đề xuất ngưỡng vận hành và phương án tối ưu
  - Quy đổi điểm hòa vốn thành chỉ tiêu vận hành hằng ngày (ví dụ: số khách/ngày hoặc số đơn/ngày tại mỗi điểm bán).
  - Đề xuất giải pháp hạ điểm hòa vốn: chuyển một phần định phí sang biến phí, điều chỉnh cơ cấu sản phẩm biên cao.

## 5. Công thức & Quy tắc kiểm soát
- Số dư đảm phí đơn vị (CM) = Giá bán đơn vị (P) - Biến phí đơn vị (V).
- Tỷ lệ số dư đảm phí (CM Ratio) = (Giá bán - Biến phí) / Giá bán.
- Sản lượng hòa vốn (BEP Units) = Tổng Định phí (F) / Số dư đảm phí đơn vị (CM).
- Doanh thu hòa vốn (BEP Revenue) = Tổng Định phí (F) / Tỷ lệ số dư đảm phí (CM Ratio).
- Biên an toàn (%) = (Doanh thu thực tế hoặc dự kiến - Doanh thu hòa vốn) / Doanh thu thực tế hoặc dự kiến.

## 6. Lỗi thường gặp & Checklist nghiệm thu
### Lỗi thực tế cần tránh
- [!] Gộp nhầm khấu hao hoặc lương nhân viên bán hàng hưởng hoa hồng sai nhóm, làm sai lệch hoàn toàn BEP.
- [!] Giả định đơn giá bán và định phí đứng yên mãi khi sản lượng tăng vọt (bỏ qua định phí bậc thang khi phải thuê thêm kho/máy).
- [!] Giảm giá bán 10% để kích cầu mà không tính trước cần phải tăng sản lượng bao nhiêu % mới giữ nguyên được tổng lợi nhuận.

### Checklist đầu ra bắt buộc
- [ ] Bảng tính Điểm hòa vốn (Break-Even Model) cho từng sản phẩm và hợp nhất toàn doanh nghiệp.
- [ ] Biểu đồ CVP (Đường Tổng doanh thu cắt đường Tổng chi phí) thể hiện rõ vùng Lỗ và vùng Lãi.
- [ ] Ma trận phân tích độ nhạy Giá bán - Sản lượng - Chi phí (Sensitivity Table).
- [ ] Bảng chỉ tiêu KPI hòa vốn quy đổi theo ngày/tuần cho bộ phận kinh doanh hoặc quản lý cửa hàng.
