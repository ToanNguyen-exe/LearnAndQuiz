# Cấu hình khi deploy

## Vấn đề

`application.properties` mặc định chứa cấu hình **chỉ dành cho dev**:

| Dòng | Vì sao nguy hiểm ở production |
|---|---|
| `spring.jpa.hibernate.ddl-auto=update` | Hibernate tự `ALTER TABLE` theo entity. Entity lệch DB thật là mất cột hoặc đổi kiểu dữ liệu, không có rollback. |
| `spring.jpa.show-sql=true` | Ghi **mọi câu SQL** ra log, kèm dữ liệu người dùng (email, mật khẩu hash, nội dung bài làm). |
| `logging.level.*=DEBUG` (5 dòng) | Log phình rất nhanh và lộ thông tin nội bộ (đường dẫn, cấu trúc bảng, query). |
| `server.error.include-stacktrace` (mặc định) | Lỗi 500 trả stacktrace về trình duyệt → lộ đường dẫn file, phiên bản thư viện, cấu trúc code. |

## Cách sửa

### 1. Dev vẫn giữ nguyên hành vi cũ

`application.properties` giờ đọc từ biến môi trường với **mặc định là giá trị dev**:

```properties
spring.jpa.hibernate.ddl-auto=${JPA_DDL_AUTO:update}
spring.jpa.show-sql=${JPA_SHOW_SQL:true}
logging.level.com.example.learnandquiz=${LOG_LEVEL_APP:DEBUG}
```

Không đổi gì khi chạy local — `./gradlew bootRun` vẫn `update` + `show-sql=true` như trước.

### 2. Production bật profile `prod`

`src/main/resources/application-prod.properties`:

```properties
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=false
logging.level.com.example.learnandquiz=INFO
server.error.include-stacktrace=never
server.error.include-message=never
```

Chạy:

```bash
java -jar learnAndQuiz-1.0-SNAPSHOT.war --spring.profiles.active=prod
# hoac
SPRING_PROFILES_ACTIVE=prod java -jar build/libs/learnAndQuiz-1.0-SNAPSHOT.war
```

⚠️ **Đổi sang `validate` nghĩa là phải tạo schema trước khi chạy.** Hibernate chỉ
kiểm tra entity khớp bảng, không tạo bảng. Trên máy chủ mới:

```bash
# 1. Tao DB
mysql -u root -p -e "CREATE DATABASE quiz_online CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 2. Sinh schema tu entity (chay 1 lan, co the dung chinh app o profile dev)
#    hoac dung mysqldump tu may dev da co schema dung
mysqldump -u root -p --no-data quiz_online > schema.sql
mysql -u root -p quiz_online < schema.sql
```

### 3. Mật khẩu DB

Không nằm trong repo. Đặt qua biến môi trường:

```bash
export DB_URL="jdbc:mysql://db-host:3306/quiz_online?useUnicode=true&characterEncoding=utf8&useSSL=true"
export DB_USERNAME=quiz_app
export DB_PASSWORD='...'
```

`application-local.properties` (đã gitignore) chỉ dùng khi chạy dev.

## Kiểm chứng

`src/test/java/com/example/learnandquiz/config/ProductionProfileTest.java` — **5 test**,
đọc thẳng file properties nên **không cần MySQL**, chạy trong 0.13 giây:

| Test | Kiểm tra |
|---|---|
| `ddlAutoIsValidate` | `ddl-auto` phải là `validate` |
| `showSqlOff` | `show-sql` phải là `false` |
| `appLogLevelIsInfo` | log app phải là `INFO` |
| `noStacktraceToClient` | `include-stacktrace` và `include-message` phải là `never` |
| `noDebugAnywhere` | quét **mọi** dòng `logging.level.*`, không dòng nào được `DEBUG` |

Đã sabotage: đổi `validate` → `update` trong file prod → **1 test fail** đúng chỗ.

Ban đầu test này viết bằng `@SpringBootTest` + `@ActiveProfiles("prod")` — nhưng nó
kết nối **MySQL thật** (mất 10 giây) và sẽ fail trên CI không có DB. Đã đổi sang
đọc file properties trực tiếp.

## Còn thiếu

- **Chưa có CI.** Không ai chạy test trước khi merge; chỉ chạy tay.
- **Chưa có migration tool** (Flyway/Liquibase). `ddl-auto=validate` sẽ báo lỗi
  nếu schema lệch, nhưng không có công cụ nâng schema có version.
- **`server.ssl.*` chưa cấu hình** — production phải chạy sau reverse proxy
  (nginx/Caddy) hoặc bật TLS trực tiếp.
- **Chưa giới hạn rate limit** cho `/auth/login` — brute force mật khẩu không bị chặn.
