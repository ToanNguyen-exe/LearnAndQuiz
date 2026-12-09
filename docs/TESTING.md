# Test tự động

Trước đây `src/test` trống — 4.090 dòng Java không có test nào. Mọi lần nâng cấp
dependency (PR #4, #5) đều phải test tay bằng `curl` trên MySQL thật.

Giờ có **23 test**, chạy trong ~16 giây, **không cần database**.

## Chạy

```bash
JAVA_HOME=<jdk-17> ./gradlew test
```

Báo cáo: `build/reports/tests/test/index.html`

⚠️ **Bắt buộc phải có `useJUnitPlatform()` trong `build.gradle`.** Thiếu nó,
Gradle mặc định dùng JUnit 4 và báo `BUILD SUCCESSFUL` mà **không chạy test nào**
(`build/test-results/test/` rỗng). Đây là bẫy đã gặp thật trong lần đầu thêm test.

## Cấu trúc

```
src/test/java/com/example/learnandquiz/
├── service/
│   ├── SubmissionServiceTest.java            7 test  (Mockito, không DB)
│   └── UserMaterialProgressServiceTest.java  4 test  (Mockito, không DB)
└── web/
    └── SecurityAuthorizationTest.java       12 test  (MockMvc + Spring Security)
```

### `SubmissionServiceTest` — luồng nộp bài

| Test | Kiểm tra |
|---|---|
| `firstSubmissionCreatesNew` | nộp lần đầu tạo bản ghi mới, URL được `trim()` |
| `resubmitUpdatesExisting` | nộp lại cập nhật bản ghi cũ, **không tạo trùng** |
| `evaluateSavesFeedbackAndTimestamp` | chấm bài lưu feedback + `gradedAt` |
| `evaluateWithNullFeedback` | feedback null vẫn set `gradedAt` |
| `evaluateMissingThrows` | id không tồn tại → `IllegalArgumentException`, không save |
| `findAllDelegates` | danh sách theo thứ tự repo |
| `findByUserAndMaterialEmpty` | chưa nộp → `Optional.empty()` |

### `UserMaterialProgressServiceTest` — tiến độ học

| Test | Kiểm tra |
|---|---|
| `createsNewWhenAbsent` | chưa có → tạo mới, `isCompleted = true`, gán đúng `userId` |
| `updatesExisting` | đã có → cập nhật, **không tạo trùng** |
| `isCompletedFalseWhenAbsent` | chưa có → `false` |
| `isCompletedReadsStoredValue` | đọc đúng giá trị đã lưu |

### `SecurityAuthorizationTest` — phân quyền ở tầng HTTP

Thay thế đúng những gì trước đây test tay bằng `curl`.

| Nhóm | Test |
|---|---|
| Khách chưa đăng nhập | `/learn`, `/user/dashboard`, `/admin/materials` → 302; `/auth/login` → 200 |
| User thường | `/admin/materials`, `/admin/submissions`, `/admin/reorder`, `/admin/users` → **403** |
| Admin | `/admin/materials`, `/admin/submissions` → 200 |
| CSRF | POST `/learn/progress` và `/learn/material/{id}/submit` thiếu token → **403** |

## Đã chứng minh test bắt được lỗi thật

Không chỉ "test xanh" — đã cố ý phá code để xác nhận test có tác dụng:

**Phá lớp 1** — đổi `.hasRole("ADMIN")` thành `.permitAll()` trong `SecurityConfig`:
```
12 tests completed, 1 failed
SecurityAuthorizationTest > Khach chua dang nhap > /admin/materials bi chan FAILED
```
Chỉ 1 fail vì dự án có **2 lớp bảo vệ**: URL-based (`SecurityConfig`) và
method-based (`@PreAuthorize("hasRole('ADMIN')")` trên `AdminController`).
Lớp 2 vẫn chặn user thường.

**Phá cả 2 lớp** — bỏ luôn `@PreAuthorize`:
```
12 tests completed, 5 failed
  User thuong > /admin/users -> 403        FAILED
  User thuong > /admin/reorder -> 403      FAILED
  User thuong > /admin/submissions -> 403  FAILED
  User thuong > /admin/materials -> 403    FAILED
  Khach chua dang nhap > /admin/materials  FAILED
```

Cả hai lần đều hoàn tác code, xác nhận `git status` sạch và `.bak` không sót.

## Giới hạn hiện tại

Test này **không** thay thế được integration test đầy đủ:

- **Không chạm database thật.** Chưa test được mapping JPA, unique constraint
  `(user_id, activity_type, activity_id)`, hay hành vi `@PrePersist` thật.
- **Không test luồng đăng ký/đăng nhập end-to-end.** `AuthController` được
  load nhưng `UserService` là mock.
- **Không test upload file** (Google Drive, PDFBox, POI).
- **Không test quiz** (`QuizService`, `QuizSession`, `UserAnswer`) — phần lớn
  nhất của ứng dụng vẫn chưa có test.

Bước tiếp theo nên làm: `@DataJpaTest` với H2 hoặc Testcontainers cho các
repository, và `@SpringBootTest` với MockMvc cho luồng auth + quiz.
