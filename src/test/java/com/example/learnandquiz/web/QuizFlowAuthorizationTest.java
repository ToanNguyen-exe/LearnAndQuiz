package com.example.learnandquiz.web;

import com.example.learnandquiz.config.SecurityConfig;
import com.example.learnandquiz.controller.UserController;
import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.Quiz;
import com.example.learnandquiz.entity.QuizSession;
import com.example.learnandquiz.entity.Result;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.repository.CategoryRepository;
import com.example.learnandquiz.repository.UserAnswerRepository;
import com.example.learnandquiz.service.FileStorageService;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.QuizService;
import com.example.learnandquiz.service.UserService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Collections;

import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.view;

/**
 * Test luong lam quiz o tang HTTP — nhung chan bao mat quan trong nhat
 * ma truoc day chua co test nao.
 *
 * LUU Y: controller nem AccessDeniedException, nhung GlobalExceptionHandler
 * bat no va tra ve status 403 + view error/403. Vi vay test assert status
 * la 403, KHONG assert exception (exception khong bao gio thoat ra khoi
 * DispatcherServlet).
 */
@WebMvcTest(controllers = UserController.class)
@Import(SecurityConfig.class)
class QuizFlowAuthorizationTest {

    @Autowired private MockMvc mockMvc;

    @MockitoBean private QuizService quizService;
    @MockitoBean private UserService userService;
    @MockitoBean private CategoryRepository categoryRepository;
    @MockitoBean private MaterialService materialService;
    @MockitoBean private UserAnswerRepository userAnswerRepository;
    @MockitoBean private FileStorageService fileStorageService;
    @MockitoBean private PasswordEncoder passwordEncoder;

    private User currentUser;
    private Quiz publishedQuiz;

    @BeforeEach
    void setUp() {
        currentUser = User.builder().id(7L).username("sv01").build();
        when(userService.findByUsername("sv01")).thenReturn(currentUser);

        publishedQuiz = Quiz.builder()
                .id(1L)
                .title("Quiz A")
                .status(Quiz.Status.published)
                .build();
    }

    @Nested
    @DisplayName("GET /user/quiz/{id}/start")
    class StartQuiz {

        @Test
        @DisplayName("quiz chua publish -> 403")
        void unpublishedQuizForbidden() throws Exception {
            Quiz draft = Quiz.builder().id(2L).title("Draft").status(Quiz.Status.draft).build();
            when(quizService.findById(2L)).thenReturn(draft);

            mockMvc.perform(get("/user/quiz/2/start").with(user("sv01").roles("USER")))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("quiz thuoc material bi khoa -> 403")
        void lockedMaterialForbidden() throws Exception {
            Material lockedMaterial = Material.builder().id(50L).title("Khoa").build();
            publishedQuiz.setMaterial(lockedMaterial);

            when(quizService.findById(1L)).thenReturn(publishedQuiz);
            when(materialService.isLockedForUser(50L, 7L)).thenReturn(true);

            mockMvc.perform(get("/user/quiz/1/start").with(user("sv01").roles("USER")))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("quiz publish va khong bi khoa -> vao duoc trang xac nhan")
        void publishedUnlockedAllowed() throws Exception {
            when(quizService.findById(1L)).thenReturn(publishedQuiz);
            when(materialService.isLockedForUser(anyLong(), eq(7L))).thenReturn(false);

            mockMvc.perform(get("/user/quiz/1/start").with(user("sv01").roles("USER")))
                    .andExpect(status().isOk())
                    .andExpect(view().name("user/start-quiz-confirmation"));
        }
    }

    @Nested
    @DisplayName("POST /user/quiz/{id}/begin")
    class BeginQuiz {

        @Test
        @DisplayName("quiz chua publish -> 403 va KHONG tao session")
        void unpublishedDoesNotCreateSession() throws Exception {
            Quiz draft = Quiz.builder().id(3L).status(Quiz.Status.draft).build();
            when(quizService.findById(3L)).thenReturn(draft);

            mockMvc.perform(post("/user/quiz/3/begin")
                            .with(user("sv01").roles("USER"))
                            .with(csrf()))
                    .andExpect(status().isForbidden());

            verify(quizService, never()).startSession(anyLong(), anyLong());
        }

        @Test
        @DisplayName("material bi khoa -> 403 va KHONG tao session")
        void lockedMaterialDoesNotCreateSession() throws Exception {
            Material lockedMaterial = Material.builder().id(60L).title("Khoa").build();
            publishedQuiz.setMaterial(lockedMaterial);
            when(quizService.findById(1L)).thenReturn(publishedQuiz);
            when(materialService.isLockedForUser(60L, 7L)).thenReturn(true);

            mockMvc.perform(post("/user/quiz/1/begin")
                            .with(user("sv01").roles("USER"))
                            .with(csrf()))
                    .andExpect(status().isForbidden());

            verify(quizService, never()).startSession(anyLong(), anyLong());
        }

        @Test
        @DisplayName("quiz hop le -> tao session va vao trang lam bai")
        void validQuizStartsSession() throws Exception {
            when(quizService.findById(1L)).thenReturn(publishedQuiz);
            when(materialService.isLockedForUser(anyLong(), eq(7L))).thenReturn(false);
            when(quizService.startSession(1L, 7L)).thenReturn(
                    QuizSession.builder().id(500L).quiz(publishedQuiz).user(currentUser).build());

            mockMvc.perform(post("/user/quiz/1/begin")
                            .with(user("sv01").roles("USER"))
                            .with(csrf()))
                    .andExpect(status().isOk())
                    .andExpect(view().name("user/take-quiz"));

            verify(quizService).startSession(1L, 7L);
        }
    }

    @Nested
    @DisplayName("GET /user/result/{id}")
    class ViewResult {

        private Result resultOwnedBy(long userId) {
            User owner = User.builder().id(userId).username("u" + userId).build();
            QuizSession session = QuizSession.builder()
                    .id(10L).user(owner).quiz(publishedQuiz).build();
            return Result.builder().id(5L).session(session).build();
        }

        @Test
        @DisplayName("ket qua cua user khac -> 403")
        void otherUsersResultForbidden() throws Exception {
            when(quizService.getResultById(5L)).thenReturn(resultOwnedBy(99L));

            mockMvc.perform(get("/user/result/5").with(user("sv01").roles("USER")))
                    .andExpect(status().isForbidden());
        }

        @Test
        @DisplayName("ket qua cua chinh minh -> xem duoc")
        void ownResultAllowed() throws Exception {
            when(quizService.getResultById(5L)).thenReturn(resultOwnedBy(7L));
            when(userAnswerRepository.findBySessionId(10L)).thenReturn(Collections.emptyList());

            mockMvc.perform(get("/user/result/5").with(user("sv01").roles("USER")))
                    .andExpect(status().isOk())
                    .andExpect(view().name("user/result"));
        }

        @Test
        @DisplayName("ket qua khong co session -> 403, khong NPE")
        void resultWithoutSessionForbidden() throws Exception {
            when(quizService.getResultById(6L)).thenReturn(Result.builder().id(6L).build());

            mockMvc.perform(get("/user/result/6").with(user("sv01").roles("USER")))
                    .andExpect(status().isForbidden());
        }
    }
}
