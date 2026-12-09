package com.example.learnandquiz.config;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;
import org.springframework.core.io.support.PropertiesLoaderUtils;

import java.io.IOException;
import java.util.Properties;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Kiem chung profile `prod` that su tat cau hinh nguy hiem khi deploy.
 *
 * Doc thang file application-prod.properties thay vi khoi dong ca Spring
 * context: khong can MySQL, chay trong vai ms, va van bat duoc truong hop
 * ai do xoa nham dong cau hinh.
 *
 * Khong dung @SpringBootTest vi no se ket noi DB that (ddl-auto=validate
 * can MySQL dang chay), nen test se fail tren may CI khong co MySQL.
 */
class ProductionProfileTest {

    private Properties prod() throws IOException {
        return PropertiesLoaderUtils.loadProperties(
                new ClassPathResource("application-prod.properties"));
    }

    @Test
    @DisplayName("prod: ddl-auto phai la validate, khong phai update")
    void ddlAutoIsValidate() throws IOException {
        assertThat(prod().getProperty("spring.jpa.hibernate.ddl-auto"))
                .as("ddl-auto=update o production se de Hibernate tu ALTER bang")
                .isEqualTo("validate");
    }

    @Test
    @DisplayName("prod: show-sql phai tat")
    void showSqlOff() throws IOException {
        assertThat(prod().getProperty("spring.jpa.show-sql")).isEqualTo("false");
    }

    @Test
    @DisplayName("prod: log ung dung phai la INFO, khong phai DEBUG")
    void appLogLevelIsInfo() throws IOException {
        assertThat(prod().getProperty("logging.level.com.example.learnandquiz"))
                .isEqualTo("INFO");
    }

    @Test
    @DisplayName("prod: khong lo stacktrace ra client")
    void noStacktraceToClient() throws IOException {
        Properties p = prod();
        assertThat(p.getProperty("server.error.include-stacktrace")).isEqualTo("never");
        assertThat(p.getProperty("server.error.include-message")).isEqualTo("never");
    }

    @Test
    @DisplayName("prod khong duoc vo tinh bat lai DEBUG o bat ky logger nao")
    void noDebugAnywhere() throws IOException {
        Properties p = prod();
        long debugLines = p.stringPropertyNames().stream()
                .filter(k -> k.startsWith("logging.level."))
                .filter(k -> "DEBUG".equalsIgnoreCase(p.getProperty(k)))
                .count();
        assertThat(debugLines).as("khong dong logging.level nao duoc la DEBUG").isZero();
    }
}
