# Nâng cấp dependency — vá CVE

Ngày: 2026-12-09

## Vì sao

Spring Boot **3.2.5** đã hết hỗ trợ từ **31/12/2024** (theo endoflife.date).
BOM của nó vẫn kéo các dependency có lỗ hổng đã biết, và sẽ không bao giờ
được vá miễn là còn ở dòng 3.2.

Quét OSV (`api.osv.dev`) theo đúng version đang dùng cho ra **71 CVE**.

## Đã làm

Override property của BOM thay vì nâng Spring Boot, để giữ rủi ro thấp
(dự án không có test tự động).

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
```

Test E2E trên MySQL 26.10.0 local, app chạy port 8081:

```
── Phân quyền ───────────────────────────────
user thường: /learn, /user/*           200
             /admin/**                 403
admin:       /admin/submissions        200
             /admin/materials          200
             /admin/reorder            200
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
8 trang (learn, category, material, dashboard, profile,
admin/materials, admin/submissions, admin/reorder)
→ 5.2–29.4 KB mỗi trang, 0 exception
```

## Việc còn lại (không làm trong lần này)

1. **Nâng Spring Boot 3.2.5 → 3.5.16** (hỗ trợ tới 30/06/2026). Cùng major,
   ít vỡ. Giải quyết được gốc rễ thay vì override thủ công.
2. **Nâng Spring Boot 4.2.0** (hỗ trợ tới 12/2027). Vá được cả 5 CVE còn lại,
   nhưng là major bump — JSP/Thymeleaf/Security 7 dễ vỡ.
3. **Gradle 8.0.2 → 8.14.8.** Đang dùng bản rất cũ. Đừng nhảy thẳng 9.x
   khi còn Spring Boot 3.2.
4. **Tắt cấu hình dev trước khi deploy:**
   `ddl-auto=update`, `show-sql=true`, 5 dòng `logging.level=DEBUG`.
5. **Thêm test tự động.** Hiện `src/test` có 0 file cho 4.090 dòng Java.
