# Học liệu đa dạng (Bài đọc, Thực hành, Bài tập, Quiz) cho Bài học

## Context
Người dùng muốn tích hợp các hoạt động học tập (quiz, thực hành, bài tập) vào cuối mỗi bài học lớn (Material). Các hoạt động này sẽ được phân loại rõ ràng (ví dụ: [Bài đọc], [Thực hành], [Quiz]) và hiển thị theo danh sách học tập ở cuối trang bài học.

## Approach
Chúng ta sẽ coi các "kiểu bài" này là các đối tượng `Quiz` được liên kết với `Material`. Để phân loại chúng một cách chuyên nghiệp, chúng ta sẽ thêm một thuộc tính `type` vào thực thể `Quiz`.

### 1. Thay đổi Model (Backend)
- Cập nhật `Quiz.java`: Thêm trường `String activityType` (giá trị: `LECTURE`, `PRACTICE`, `EXERCISE`, `QUIZ`).
- Cập nhật Controller/Service để đảm bảo dữ liệu này được truyền xuống.

### 2. Thay đổi Giao diện (Frontend - `learn-view.jsp`)
- Thay thế phần "Quiz của bài học" hiện tại bằng một section mới mang tên "Nội dung học tập".
- Hiển thị danh sách các mục theo phong cách "Learning Path":
    - Mỗi mục có Icon đại diện (Book cho Lecture, Code cho Practice, Pencil cho Exercise, Question cho Quiz).
    - Có nhãn phân loại (ví dụ: `[Thực hành]`).
    - Có trạng thái (nếu có thể, ví dụ: Hoàn thành/Chưa hoàn thành).

### 3. Thay đổi CSS (`learn-page.css` hoặc `main.css`)
- Tạo style cho danh sách học tập mới (Activity List).
- Style cho các loại badge và icon khác nhau.

## Critical Files
- `src/main/java/com/example/learnandquiz/entity/Quiz.java`
- `src/main/webapp/WEB-INF/jsp/learn/learn-view.jsp`
- `src/main/resources/static/css/learn-page.css`
- `src/main/java/com/example/learnandquiz/controller/LearnController.java` (nếu cần xử lý logic phân loại)

## Verification Section
1. **Database**: Kiểm tra xem trường `activity_type` đã được thêm vào bảng `quizzes` chưa.
2. **Admin**: (Optional) Kiểm tra xem khi tạo Quiz có thể chọn loại bài không.
3. **User**: Truy cập một bài học (Material), kéo xuống dưới cùng để thấy danh sách "Nội dung học tập" với các icon và nhãn phân loại đúng.
4. **Functionality**: Click vào từng mục để bắt đầu làm bài đó.
