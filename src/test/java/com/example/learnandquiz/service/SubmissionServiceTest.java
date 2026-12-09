package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.Submission;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.repository.SubmissionRepository;
import com.example.learnandquiz.service.impl.SubmissionServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * Unit test cho luong nop bai — khong can DB, mock repository.
 */
@ExtendWith(MockitoExtension.class)
class SubmissionServiceTest {

    @Mock
    private SubmissionRepository submissionRepository;

    @Mock
    private MaterialService materialService;

    @Mock
    private UserService userService;

    @InjectMocks
    private SubmissionServiceImpl submissionService;

    private Material material;
    private User user;

    @BeforeEach
    void setUp() {
        material = Material.builder().id(10L).title("Bai tap 1").build();
        user = User.builder().id(5L).username("sv01").build();
    }

    @Nested
    @DisplayName("submit()")
    class Submit {

        @Test
        @DisplayName("lan dau nop thi tao ban ghi moi, trim URL")
        void firstSubmissionCreatesNew() {
            when(materialService.findById(10L)).thenReturn(material);
            when(userService.findById(5L)).thenReturn(user);
            when(submissionRepository.findByUserIdAndMaterialId(5L, 10L)).thenReturn(Optional.empty());
            when(submissionRepository.save(any(Submission.class)))
                    .thenAnswer(inv -> inv.getArgument(0));

            Submission result = submissionService.submit(10L, 5L, "  https://github.com/x/y  ");

            assertThat(result.getSubmissionUrl()).isEqualTo("https://github.com/x/y");
            assertThat(result.getMaterial()).isSameAs(material);
            assertThat(result.getUser()).isSameAs(user);
            assertThat(result.getSubmittedAt()).isNotNull();

            ArgumentCaptor<Submission> captor = ArgumentCaptor.forClass(Submission.class);
            verify(submissionRepository).save(captor.capture());
            assertThat(captor.getValue().getSubmissionUrl()).isEqualTo("https://github.com/x/y");
        }

        @Test
        @DisplayName("nop lai thi cap nhat ban ghi cu, khong tao trung")
        void resubmitUpdatesExisting() {
            Submission existing = Submission.builder()
                    .id(99L)
                    .material(material)
                    .user(user)
                    .submissionUrl("https://old.url")
                    .submittedAt(LocalDateTime.now().minusDays(2))
                    .build();

            when(materialService.findById(10L)).thenReturn(material);
            when(userService.findById(5L)).thenReturn(user);
            when(submissionRepository.findByUserIdAndMaterialId(5L, 10L)).thenReturn(Optional.of(existing));
            when(submissionRepository.save(any(Submission.class)))
                    .thenAnswer(inv -> inv.getArgument(0));

            Submission result = submissionService.submit(10L, 5L, "https://new.url");

            assertThat(result.getId()).isEqualTo(99L);
            assertThat(result.getSubmissionUrl()).isEqualTo("https://new.url");

            ArgumentCaptor<Submission> captor = ArgumentCaptor.forClass(Submission.class);
            verify(submissionRepository).save(captor.capture());
            assertThat(captor.getValue().getId()).isEqualTo(99L);
        }
    }

    @Nested
    @DisplayName("evaluate()")
    class Evaluate {

        @Test
        @DisplayName("cham bai thi luu feedback va set gradedAt")
        void evaluateSavesFeedbackAndTimestamp() {
            Submission existing = Submission.builder()
                    .id(7L)
                    .feedback(null)
                    .gradedAt(null)
                    .build();

            when(submissionRepository.findById(7L)).thenReturn(Optional.of(existing));
            when(submissionRepository.save(any(Submission.class)))
                    .thenAnswer(inv -> inv.getArgument(0));

            Submission result = submissionService.evaluate(7L, "  Bai lam tot  ");

            assertThat(result.getFeedback()).isEqualTo("Bai lam tot");
            assertThat(result.getGradedAt()).isNotNull();
        }

        @Test
        @DisplayName("feedback null thi luu null, van set gradedAt")
        void evaluateWithNullFeedback() {
            Submission existing = Submission.builder().id(8L).build();

            when(submissionRepository.findById(8L)).thenReturn(Optional.of(existing));
            when(submissionRepository.save(any(Submission.class)))
                    .thenAnswer(inv -> inv.getArgument(0));

            Submission result = submissionService.evaluate(8L, null);

            assertThat(result.getFeedback()).isNull();
            assertThat(result.getGradedAt()).isNotNull();
        }

        @Test
        @DisplayName("id khong ton tai thi nem IllegalArgumentException")
        void evaluateMissingThrows() {
            when(submissionRepository.findById(404L)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> submissionService.evaluate(404L, "x"))
                    .isInstanceOf(IllegalArgumentException.class)
                    .hasMessageContaining("Không tìm thấy bài nộp");

            verify(submissionRepository, never()).save(any());
        }
    }

    @Nested
    @DisplayName("truy van")
    class Queries {

        @Test
        @DisplayName("findAll tra ve danh sach theo thu tu repo")
        void findAllDelegates() {
            List<Submission> rows = List.of(
                    Submission.builder().id(2L).build(),
                    Submission.builder().id(1L).build());
            when(submissionRepository.findAllByOrderBySubmittedAtDesc()).thenReturn(rows);

            assertThat(submissionService.findAll()).hasSize(2).isSameAs(rows);
        }

        @Test
        @DisplayName("findByUserAndMaterial tra ve Optional rong khi chua nop")
        void findByUserAndMaterialEmpty() {
            when(submissionRepository.findByUserIdAndMaterialId(5L, 10L)).thenReturn(Optional.empty());

            assertThat(submissionService.findByUserAndMaterial(5L, 10L)).isEmpty();
        }
    }
}
