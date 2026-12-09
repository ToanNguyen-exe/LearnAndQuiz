# Nâng cấp dependency — vá CVE

Ngày: 2026-12-09

## Trạng thái hiện tại

**Spring Boot 3.5.16** · Gradle **8.14.8** · Java 17
→ hỗ trợ đến **30/06/2026** · **5 CVE còn lại, không áp dụng được**

## Vì sao

Spring Boot **3.2.5** đã hết hỗ trợ từ **31/12/2024** (theo endoflife.date).
BOM của nó vẫn kéo các dependency có lỗ hổng đã biết, và sẽ không bao giờ
được vá miễn là còn ở dòng 3.2.

Quét OSV (`api.osv.dev`) theo đúng version đang dùng cho ra **71 CVE**.

## Bước 1 — override property của BOM (đã xong)

Override property trước, để tách rủi ro: nếu nâng Spring Boot vỡ thì vẫn
có bản vá bảo mật chạy được.

**Quan trọng:** `io.spring.dependency-management` quản lý version qua
**property** của BOM, không qua `resolutionStrategy.force`. Dùng `force`
sẽ bị BOM ghi đè — đã thử và xác nhận version vẫn là bản cũ
(10.1.20 / 6.1.6 / 2.15.4). Phải dùng đúng tên property mà
`spring-boot-dependencies` khai báo.

| Property | Trước | Sau | CVE |
|---|---|---|---|
| `tomcat.version` | 10.1.20 | **10.1.62** | 38 → 0 |
| `spring-framework.version` | 6.1.6 | **6.2.19** | 19 → 3 |
| `spring-security.version` | 6.2.4 | **6.2.8** | 1 → 2 |
| `jackson-bom.version` | 2.15.4 | **2.21.9** | 12 → 0 |
| `poi-ooxml` (khai báo trực tiếp) | 5.2.5 | **5.4.1** | 1 → 0 |

## Bước 2 — nâng Spring Boot 3.2.5 → 3.5.16 (đã xong)

Kèm `io.spring.dependency-management` 1.1.4 → 1.1.7.

Kéo theo (BOM 3.5.16 tự chọn):
- Hibernate 6.4.4 → **6.6.53.Final**
- mysql-connector-j 8.3.0 → **9.7.0**

⚠️ **Bắt buộc nâng Gradle trước:** `spring-core 6.2.19` có multi-release
entry `META-INF/versions/21/...` (class file major version 65). Gradle
**8.0.2 không đọc được**, báo:

```
Failed to create Jar file ...spring-core-6.2.19.jar
Caused by: IllegalArgumentException: Unsupported class file major version 65
```

Nên phải lên **Gradle 8.14.8** trước. Lưu ý: task `gradlew wrapper` cũng
cần configure project nên cũng hỏng theo — phải sửa trực tiếp
`gradle/wrapper/gradle-wrapper.properties`.

**Kết quả: 71 CVE → 5 CVE.**

## 5 CVE còn lại — không áp dụng được

| CVE | Thư viện | Vá ở | Vì sao không ảnh hưởng |
|---|---|---|---|
| CVE-2026-47838 | spring-security-web | 6.5.11 | Cần dùng **X.509 client cert auth**; dự án dùng form login |
| CVE-2026-22732 | spring-security-web | 6.5.9 / 7.0.4 | HTTP headers không ghi dưới một số điều kiện |
| CVE-2026-59281 | spring-web | 7.0.9 | Cần **`EscapedErrors`**; dự án không dùng |
| CVE-2026-47890 | spring-webmvc | 7.0.9 | Cần **SSE (`SseEmitter`)**; dự án không dùng |
| CVE-2026-47884 | spring-webmvc | 7.0.9 | Cần **`XsltView`**; dự án không dùng |

Đã kiểm tra bằng `grep`: `X509`, `SseEmitter`, `XsltView`, `EscapedErrors`
đều **0 lần xuất hiện** trong `src/main/`. Đây là bản vá chỉ có ở
Spring Framework 7 / Spring Security 6.5 — tức Spring Boot 4.x.

## Kiểm chứng

``` 
./gradlew clean build -x test        → BUILD SUCCESSFUL
unzip -l build/libs/*.war | grep jar → tomcat-embed-core-10.1.62.jar
                                       spring-webmvc-6.2.19.jar
                                       spring-security-web-6.2.8.jar
                                       jackson-databind-2.21.9.jar
                                       poi-ooxml-5.4.1.jar
                                       hibernate-core-6.6.53.Final.jar
                                       mysql-connector-j-9.7.0.jar
```

Test E2E trên MySQL 26.10.0 local, app chạy port 8081:

```
── Phân quyền ───────────────────────────────
user thường: /learn, /user/*           200
             /admin/**                 403
admin:       /admin/submissions        200
             /admin/materials          200
             /admin/reorder            200
             /admin/users              200
khách:       /learn, /admin            302

── Nộp bài ──────────────────────────────────
POST /learn/material/1/submit          302 → DB có row
POST /admin/submissions/1/evaluate     302 → feedback + graded_at lưu

── Tiến độ ──────────────────────────────────
POST /learn/progress completed=true    {"success":true,"completed":true}
                                       DB is_completed=1
POST completed=false                   DB is_completed=0, completed_at NULL
GET /learn/category/1                  checkbox render "checked"

── Render ───────────────────────────────────
11 trang, 0 exception.
So sánh byte với bản trước khi nâng (sau khi chuẩn hoá CSRF token):
  8/8 trang giống hệt từng byte → không có regression render.
  Chỉ khác: CSRF token ngẫu nhiên, và timestamp của submission mới.
```

## Việc còn lại (không làm trong lần này)

1. **Nâng Spring Boot 4.2.0** (hỗ trợ tới 12/2027). Vá được cả 5 CVE còn lại,
   nhưng là major bump — JSP/Security 7 dễ vỡ. Cần bộ test tự động trước.
2. **Tắt cấu hình dev trước khi deploy:**
   `ddl-auto=update`, `show-sql=true`, 5 dòng `logging.level=DEBUG`.
3. **Thêm test tự động.** Hiện `src/test` có 0 file cho 4.090 dòng Java.
   Đây là lý do mọi lần nâng cấp đều phải test tay bằng curl.
4. **Cân nhắc bỏ override property** — giờ BOM 3.5.16 đã tự chọn version tốt;
   override chỉ cần cho 4 gói. Có thể dọn sau khi xác nhận BOM đủ mới.
