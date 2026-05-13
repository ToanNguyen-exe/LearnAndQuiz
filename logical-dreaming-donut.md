# Plan: Đồng bộ Sidebar Admin và Layout các trang Admin

## Context
Hiện tại sidebar admin chỉ có ở trang `dashboard.jsp`, còn các trang quản lý khác như người dùng, tài liệu, quiz... không có sidebar, gây mất đồng bộ trong trải nghiệm người dùng.

## Proposed Changes

### 1. Tách Sidebar thành Component dùng chung
- Tạo file `src/main/webapp/WEB-INF/jsp/common/sidebar.jsp`.
- Chuyển logic sidebar từ `dashboard.jsp` sang file này.
- Thêm logic kiểm tra URL để tự động thêm class `active` vào menu tương ứng.

### 2. Thống nhất Layout Admin trong CSS
- Chỉnh sửa `src/main/resources/static/css/main.css`.
- Đảm bảo `.admin-layout` sử dụng `display: flex`.
- `.admin-sidebar` có chiều rộng cố định (260px) và `sticky`.
- `.admin-main` sẽ chiếm phần còn lại của màn hình.

### 3. Cập nhật các trang Admin
Thay thế layout hiện tại của các trang sau bằng cấu trúc `<div class="admin-layout">`:
- `src/main/webapp/WEB-INF/jsp/admin/dashboard.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/manage-users.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/manage-materials.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/manage-quizzes.jsp`
- `src/main/webapp/WEB-INF/jsp/admin/manage-results.jsp`

## Verification Plan

### Automated Tests
- Không áp dụng cho thay đổi UI/Layout này.

### Manual Verification
1. Truy cập `/admin/dashboard`: Kiểm tra sidebar hiển thị bên trái, menu "Trang chủ" được active.
2. Click vào "Người dùng": Kiểm tra trang chuyển hướng, sidebar vẫn hiển thị bên trái, menu "Người dùng" được active.
3. Kiểm tra tương tự với "Bài học", "Quiz", "Kết quả".
4. Kiểm tra trên màn hình nhỏ (mobile) xem sidebar có ẩn/hiển thị đúng theo CSS responsive hiện có không.
