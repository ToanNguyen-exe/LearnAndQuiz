# Test tự động

Trước đây `src/test` trống — 4.090 dòng Java không có test nào. Mọi lần nâng cấp
dependency (PR #4, #5) đều phải test tay bằng `curl` trên MySQL thật.

Giờ có **45 test**, chạy trong ~16 giây, **không cần database**.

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
│   ├── QuizServiceTest.java                 22 test  (Mockito, không DB)
│   └── UserMaterialProgressServiceTest.java  4 test  (Mockito, không DB)
└── web/
    └── SecurityAuthorizationTest.java       12 test  (MockMvc + Spring Security)
```

### `QuizServiceTest` — chấm điểm và validate publish

Phần lớn nhất của ứng dụng, trước đây không có test nào.

| Nhóm | Test |
|---|---|
| **Chấm điểm** | đúng hết → 100 · sai hết → 0 · 1/3 → **33.33** (làm tròn `HALF_UP`) · không trả lời → 0 · quiz rỗng → 0, **không chia cho 0** |
| **Nhiều đáp án** | chọn đủ mới tính đúng · thiếu 1 → sai · chọn thêm đáp án sai → sai |
| **Cờ `UserAnswer.isCorrect`** | chọn thiếu → `false` · chọn thừa → `false` · chọn đủ → `true` |
| **Session** | session của user khác → `IllegalArgumentException`, không lưu gì · nộp lần 2 trả kết quả cũ, **không chấm lại** · nộp set `status=submitted` + `endedAt` |
| **Publish** | không có câu hỏi → từ chối · câu hỏi < 2 đáp án → từ chối · không có đáp án đúng → từ chối · chọn-1 mà 2 đáp án đúng → từ chối · nhiều đáp án 2 cái đúng → hợp lệ |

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

### Phá logic chấm điểm quiz

Đổi `correctSetEquals` từ so-sánh-tập-hợp sang "chỉ cần trùng 1 đáp án":

```java
// gốc
return !chosen.isEmpty() && chosen.equals(correct);
// phá
return chosen.stream().anyMatch(correct::contains);
```

**Lần đầu thử: 0 fail** — phát hiện lỗ hổng trong chính bộ test. Lý do: điểm số
dùng `.equals()` inline (dòng 213), còn `correctSetEquals` chỉ dùng cho cờ
`UserAnswer.isCorrect`. Test cũ chỉ kiểm tra **điểm số**, không kiểm tra cờ
từng đáp án.

Đã thêm 3 test phủ đúng chỗ đó (`partialMultipleChoiceMarksAnswersIncorrect`,
`extraWrongOptionMarksAnswersIncorrect`, `fullCorrectMarksAllAnswersCorrect`).
Phá lại:

```
22 tests completed, 2 failed
  chon thieu dap an dung: UserAnswer phai danh isCorrect=false  FAILED
  chon them dap an sai: UserAnswer phai danh isCorrect=false    FAILED
```

### Phá validate publish

Bỏ check "câu chọn-1 nhưng có nhiều đáp án đúng":

```
19 tests completed, 1 failed
  publishQuiz() > cau chon 1 ma co 2 dap an dung -> tu choi  FAILED
```

## Giới hạn hiện tại

Test này **không** thay thế được integration test đầy đủ:

- **Không chạm database thật.** Chưa test được mapping JPA, unique constraint
  `(user_id, activity_type, activity_id)`, hay hành vi `@PrePersist` thật.
  Toàn bộ `QuizServiceTest` chạy trên `Quiz` dựng tay, không qua Hibernate.
- **Không test luồng đăng ký/đăng nhập end-to-end.** `AuthController` được
  load nhưng `UserService` là mock.
- **Không test upload file** (Google Drive, PDFBox, POI).
- **Không test repository** — các query như `findPublishedByCategoryId`,
  `getQuizStats()` (native query) chưa được kiểm chứng.
- **Không test controller quiz** (`UserController` `/user/quiz/{id}/start`,
  `/user/quiz/submit`) ở tầng HTTP — mới test service.

Bước tiếp theo nên làm: `@DataJpaTest` với H2 hoặc Testcontainers cho các
repository, và `@SpringBootTest` với MockMvc cho luồng auth + quiz.
