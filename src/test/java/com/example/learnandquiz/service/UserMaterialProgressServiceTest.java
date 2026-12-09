package com.example.learnandquiz.service;

import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.entity.UserMaterialProgress;
import com.example.learnandquiz.repository.UserMaterialProgressRepository;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * Unit test cho tien do hoc — khong can DB.
 */
@ExtendWith(MockitoExtension.class)
class UserMaterialProgressServiceTest {

    @Mock
    private UserMaterialProgressRepository repository;

    @InjectMocks
    private UserMaterialProgressService service;

    @Test
    @DisplayName("chua co ban ghi thi tao moi voi isCompleted = true")
    void createsNewWhenAbsent() {
        when(repository.findByUserIdAndActivityTypeAndActivityId(1L, "material", 10L))
                .thenReturn(Optional.empty());
        when(repository.save(any(UserMaterialProgress.class)))
                .thenAnswer(inv -> inv.getArgument(0));

        boolean result = service.updateProgress(1L, "material", 10L, true);

        assertThat(result).isTrue();

        ArgumentCaptor<UserMaterialProgress> captor = ArgumentCaptor.forClass(UserMaterialProgress.class);
        verify(repository).save(captor.capture());
        UserMaterialProgress saved = captor.getValue();
        assertThat(saved.getActivityType()).isEqualTo("material");
        assertThat(saved.getActivityId()).isEqualTo(10L);
        assertThat(saved.getIsCompleted()).isTrue();
        assertThat(saved.getUser()).isNotNull();
        assertThat(saved.getUser().getId()).isEqualTo(1L);
    }

    @Test
    @DisplayName("da co ban ghi thi cap nhat, khong tao trung")
    void updatesExisting() {
        UserMaterialProgress existing = UserMaterialProgress.builder()
                .id(55L)
                .activityType("quiz")
                .activityId(3L)
                .isCompleted(true)
                .build();

        when(repository.findByUserIdAndActivityTypeAndActivityId(1L, "quiz", 3L))
                .thenReturn(Optional.of(existing));
        when(repository.save(any(UserMaterialProgress.class)))
                .thenAnswer(inv -> inv.getArgument(0));

        boolean result = service.updateProgress(1L, "quiz", 3L, false);

        assertThat(result).isFalse();

        ArgumentCaptor<UserMaterialProgress> captor = ArgumentCaptor.forClass(UserMaterialProgress.class);
        verify(repository).save(captor.capture());
        assertThat(captor.getValue().getId()).isEqualTo(55L);
        assertThat(captor.getValue().getIsCompleted()).isFalse();
    }

    @Test
    @DisplayName("isCompleted tra false khi chua co ban ghi")
    void isCompletedFalseWhenAbsent() {
        when(repository.findByUserIdAndActivityTypeAndActivityId(1L, "material", 99L))
                .thenReturn(Optional.empty());

        assertThat(service.isCompleted(1L, "material", 99L)).isFalse();
    }

    @Test
    @DisplayName("isCompleted tra dung gia tri da luu")
    void isCompletedReadsStoredValue() {
        UserMaterialProgress row = UserMaterialProgress.builder()
                .id(1L).activityType("material").activityId(2L).isCompleted(true).build();
        when(repository.findByUserIdAndActivityTypeAndActivityId(1L, "material", 2L))
                .thenReturn(Optional.of(row));

        assertThat(service.isCompleted(1L, "material", 2L)).isTrue();
    }
}
