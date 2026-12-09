# Test tự động

Trước đây `src/test` trống — 4.090 dòng Java không có test nào. Mọi lần nâng cấp
dependency (PR #4, #5) đều phải test tay bằng `curl` trên MySQL thật.

Giờ có **84 test**, chạy trong ~35 giây, **không cần MySQL thật** cho phần lớn.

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
├── repository/
│   ├── QuizRepositoryTest.java               8 test  (@DataJpaTest + H2)
│   ├── ResultRepositoryTest.java             7 test  (@DataJpaTest + H2)
│   └── UserMaterialProgressRepositoryTest.java 10 test (@DataJpaTest + H2)
└── web/
    ├── SecurityAuthorizationTest.java       12 test  (MockMvc + Spring Security)
    └── QuizFlowAuthorizationTest.java        9 test  (MockMvc + Spring Security)

src/test/resources/application-test.properties   # H2 MODE=MySQL
```

### `QuizFlowAuthorizationTest` — luồng làm quiz ở tầng HTTP

Những chặn bảo mật quan trọng nhất của luồng thi, trước đây chưa có test nào.

| Nhóm | Test |
|---|---|
| `GET /user/quiz/{id}/start` | quiz **chưa publish** → 403 · quiz thuộc material **bị khoá** → 403 · publish + không khoá → 200 view `start-quiz-confirmation` |
| `POST /user/quiz/{id}/begin` | chưa publish → 403 **và không tạo session** · material bị khoá → 403 **và không tạo session** · hợp lệ → tạo session, view `take-quiz` |
| `GET /user/result/{id}` | kết quả **của user khác** → 403 · của chính mình → 200 · result không có session → 403, **không NPE** |

⚠️ **Bài học khi viết test này:** controller ném `AccessDeniedException`, nhưng
`GlobalExceptionHandler` bắt nó và trả **403 + view `error/403`**. Exception
**không bao giờ thoát ra** khỏi `DispatcherServlet`, nên `assertThatThrownBy`
sẽ fail với "Expecting code to raise a throwable" dù app chặn đúng. Phải assert
`status().isForbidden()`, không phải assert exception.

### Test repository — `@DataJpaTest` + H2

Trước đây các query JPQL tự viết **chưa từng được chạy thử**. Lỗi JPQL chỉ lộ ra
khi thực thi, nên đây là vùng rủi ro cao nhất.

H2 chạy ở `MODE=MySQL` trong bộ nhớ (`application-test.properties`), không cần
Docker hay MySQL cài sẵn — ai clone repo cũng chạy test được.

| File | Nội dung |
|---|---|
| `QuizRepositoryTest` | `findAllPublished` loại draft · `findPublishedByMaterialId` lọc đúng · `findPublishedByCategoryId` sắp xếp `sortOrder` tăng và không lẫn category khác · `findByIdWithCategoryAndMaterial` **fetch được quan hệ LAZY** sau `em.clear()` · `findByStatus` · `deleteByMaterialId` chỉ xoá đúng material · quiz không có category vẫn lưu |
| `ResultRepositoryTest` | `getQuizStats` gom nhóm: count/avg/max/min · rỗng khi chưa có kết quả · sắp xếp theo title · `getUserStats` gom theo user · `getUserQuizStats` **chỉ tính lượt của user được chỉ định** · `findBySessionId` |
| `UserMaterialProgressRepositoryTest` | **unique constraint `(user_id, activity_type, activity_id)` chặn trùng** · cùng `activityId` khác `type` là 2 bản ghi riêng · `@PrePersist` set `completed_at` khi `true` và để `NULL` khi `false` · `@PreUpdate` set khi `false→true` và **xoá về NULL** khi `true→false` · tiến độ user khác không lẫn sang |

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

### Phá query repository

Ba hướng, cả ba đều bị bắt:

| Phá gì | Test fail |
|---|---|
| Bỏ `AND q.status = 'published'` khỏi `findPublishedByCategoryId` | `findPublishedByCategoryId loc dung category, sap xep sortOrder tang dan` |
| Đổi `ORDER BY q.sortOrder ASC` → `DESC` | `findPublishedByCategoryId loc dung category, sap xep sortOrder tang dan` |
| Bỏ `@UniqueConstraint` khỏi `UserMaterialProgress` | `unique constraint: khong the tao 2 ban ghi trung (user,type,id)` |

Mỗi lần đều `git checkout` hoàn tác, xác nhận `git diff src/main/java` rỗng.

### Phá chặn bảo mật luồng quiz

Ba lỗ hổng thật, cả ba đều bị bắt:

| Bỏ check gì trong `UserController` | Test fail |
|---|---|
| `if (quiz.getStatus() != published) throw` ở `startQuiz` | `quiz chua publish -> 403` |
| `if (!Objects.equals(session.getUser().getId(), currentUser.getId())) throw` | `ket qua cua user khac -> 403` |
| `if (materialService.isLockedForUser(...)) throw` | `quiz thuoc material bi khoa -> 403` |

Mỗi lần: `9 tests, 1 failures` — đúng một test, đúng chỗ vừa phá. Đã hoàn tác,
`git diff src/main/java` rỗng.

## Giới hạn hiện tại

Test này **không** thay thế được integration test đầy đủ:

- **Repository chỉ test trên H2**, không phải MySQL thật. H2 `MODE=MySQL` hiểu
  phần lớn cú pháp, nhưng chưa kiểm chứng: `ENUM(...)` thật của MySQL,
  collation `utf8mb4_unicode_ci`, index/optimizer, hay native query MySQL-specific.
- **Không test luồng đăng ký/đăng nhập end-to-end.** `AuthController` được
  load nhưng `UserService` là mock.
- **Không test upload file** (Google Drive, PDFBox, POI).
- **Không test `MaterialLock`, `Comment`, `Material`, `QuizSession` repository**.
- **Không test upload qua controller** (`/user/profile/avatar`, `/user/profile/background`).

Bước tiếp theo nên làm: Testcontainers với MySQL thật cho repository (để kiểm
chứng `ENUM(...)`, collation, và optimizer), và `@SpringBootTest` + MockMvc cho
luồng auth + quiz end-to-end.
