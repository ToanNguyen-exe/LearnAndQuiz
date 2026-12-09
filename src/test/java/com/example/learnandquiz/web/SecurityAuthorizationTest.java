package com.example.learnandquiz.web;

import com.example.learnandquiz.config.SecurityConfig;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.context.annotation.Import;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;

import com.example.learnandquiz.controller.AdminController;
import com.example.learnandquiz.controller.AuthController;
import com.example.learnandquiz.controller.LearnController;
import com.example.learnandquiz.controller.UserController;
import com.example.learnandquiz.repository.UserAnswerRepository;
import com.example.learnandquiz.service.CommentService;
import com.example.learnandquiz.service.FileStorageService;
import com.example.learnandquiz.service.GoogleDriveService;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.QuizService;
import com.example.learnandquiz.service.SubmissionService;
import com.example.learnandquiz.service.UserMaterialProgressService;
import com.example.learnandquiz.service.UserService;
import com.example.learnandquiz.repository.CategoryRepository;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Kiem tra phan quyen o tang HTTP — khong can DB.
 *
 * Day la lop bao ve cho dung nhung gi da test tay bang curl:
 * user thuong khong vao duoc /admin/**, khach bi chan khoi trang can dang nhap.
 */
@WebMvcTest(controllers = {AdminController.class, AuthController.class, LearnController.class, UserController.class})
@Import(SecurityConfig.class)
class SecurityAuthorizationTest {

    @Autowired
    private MockMvc mockMvc;

    // --- mock toan bo bean ma controller can, de context len duoc ---
    @MockitoBean private UserService userService;
    @MockitoBean private PasswordEncoder passwordEncoder;
    @MockitoBean private QuizService quizService;
    @MockitoBean private MaterialService materialService;
    @MockitoBean private CommentService commentService;
    @MockitoBean private CategoryRepository categoryRepository;
    @MockitoBean private GoogleDriveService googleDriveService;
    @MockitoBean private SubmissionService submissionService;
    @MockitoBean private UserMaterialProgressService progressService;
    @MockitoBean private UserAnswerRepository userAnswerRepository;
    @MockitoBean private FileStorageService fileStorageService;

    @Nested
    @DisplayName("Khach chua dang nhap")
    class Anonymous {

        @Test
        @DisplayName("/learn bi chan (302 ve login)")
        void learnRequiresAuth() throws Exception {
            mockMvc.perform(get("/learn")).andExpect(status().is3xxRedirection());
        }

        @Test
        @DisplayName("/user/dashboard bi chan")
        void dashboardRequiresAuth() throws Exception {
            mockMvc.perform(get("/user/dashboard")).andExpect(status().is3xxRedirection());
        }

        @Test
        @DisplayName("/admin/materials bi chan")
        void adminRequiresAuth() throws Exception {
            mockMvc.perform(get("/admin/materials")).andExpect(status().is3xxRedirection());
        }

        @Test
        @DisplayName("/auth/login duoc phep")
        void loginPagePermitted() throws Exception {
            mockMvc.perform(get("/auth/login")).andExpect(status().isOk());
        }
    }

    @Nested
    @DisplayName("User thuong")
    class RegularUser {

        @Test
        @DisplayName("/admin/materials -> 403")
        void adminMaterialsForbidden() throws Exception {
            mockMvc.perform(get("/admin/materials").with(userUser()))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("/admin/submissions -> 403")
        void adminSubmissionsForbidden() throws Exception {
            mockMvc.perform(get("/admin/submissions").with(userUser()))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("/admin/reorder -> 403")
        void adminReorderForbidden() throws Exception {
            mockMvc.perform(get("/admin/reorder").with(userUser()))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("/admin/users -> 403")
        void adminUsersForbidden() throws Exception {
            mockMvc.perform(get("/admin/users").with(userUser()))
                    .andExpect(status().isForbidden());
        }
    }

    @Nested
    @DisplayName("Admin")
    class Admin {

        @Test
        @DisplayName("/admin/materials duoc phep")
        void adminMaterialsOk() throws Exception {
            mockMvc.perform(get("/admin/materials").with(adminUser()))
                    .andExpect(status().isOk());
        }

        @Test
        @DisplayName("/admin/submissions duoc phep")
        void adminSubmissionsOk() throws Exception {
            mockMvc.perform(get("/admin/submissions").with(adminUser()))
                    .andExpect(status().isOk());
        }
    }

    @Nested
    @DisplayName("CSRF")
    class Csrf {

        @Test
        @DisplayName("POST /learn/progress thieu CSRF -> 403")
        void progressPostWithoutCsrfForbidden() throws Exception {
            mockMvc.perform(post("/learn/progress")
                            .param("activityType", "material")
                            .param("activityId", "1")
                            .param("completed", "true")
                            .with(userUser()))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("POST /learn/material/1/submit thieu CSRF -> 403")
        void submitPostWithoutCsrfForbidden() throws Exception {
            mockMvc.perform(post("/learn/material/1/submit")
                            .param("submissionUrl", "https://x.y")
                            .with(userUser()))
                    .andExpect(status().isForbidden());
        }
    }

    // --- helper tao request post-processor ---
    private static org.springframework.test.web.servlet.request.RequestPostProcessor userUser() {
        return org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user("sv01").roles("USER");
    }

    private static org.springframework.test.web.servlet.request.RequestPostProcessor adminUser() {
        return org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user("admin").roles("ADMIN");
    }
}
