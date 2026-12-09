package com.example.learnandquiz.repository;

import com.example.learnandquiz.entity.Category;
import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.Quiz;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.test.autoconfigure.orm.jpa.TestEntityManager;
import org.springframework.test.context.ActiveProfiles;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * Test repository tren H2 (MODE=MySQL), khong cham MySQL that.
 *
 * Muc tieu: kiem chung cac query JPQL tu viet — cho de sai nhat trong
 * lop repository, vi loi JPQL chi lo ra khi chay that.
 */
@DataJpaTest
@ActiveProfiles("test")
class QuizRepositoryTest {

    @Autowired
    private QuizRepository quizRepository;

    @Autowired
    private TestEntityManager em;

    private Category categoryA;
    private Category categoryB;
    private Material materialA;

    @BeforeEach
    void setUp() {
        categoryA = em.persist(Category.builder().name("Category A").build());
        categoryB = em.persist(Category.builder().name("Category B").build());

        materialA = em.persist(Material.builder()
                .title("Material A")
                .type(Material.Type.text)
                .category(categoryA)
                .sortOrder(1)
                .build());

        em.flush();
    }

    private Quiz quiz(String title, Quiz.Status status, Category cat, Material mat, int sortOrder) {
        return em.persist(Quiz.builder()
                .title(title)
                .status(status)
                .category(cat)
                .material(mat)
                .sortOrder(sortOrder)
                .createdAt(LocalDateTime.now())
                .build());
    }

    @Test
    @DisplayName("findAllPublished chi tra quiz da publish, loai draft")
    void findAllPublishedExcludesDrafts() {
        quiz("Pub 1", Quiz.Status.published, categoryA, materialA, 1);
        quiz("Draft 1", Quiz.Status.draft, categoryA, materialA, 2);
        quiz("Pub 2", Quiz.Status.published, categoryB, null, 3);
        em.flush();

        List<Quiz> result = quizRepository.findAllPublished();

        assertThat(result).hasSize(2);
        assertThat(result).allMatch(q -> q.getStatus() == Quiz.Status.published);
        assertThat(result).extracting(Quiz::getTitle)
                .containsExactlyInAnyOrder("Pub 1", "Pub 2");
    }

    @Test
    @DisplayName("findPublishedByMaterialId loc dung material va status")
    void findPublishedByMaterialId() {
        Material other = em.persist(Material.builder()
                .title("Material B").type(Material.Type.text).category(categoryA).sortOrder(2).build());
        em.flush();

        quiz("Match", Quiz.Status.published, categoryA, materialA, 1);
        quiz("Other material", Quiz.Status.published, categoryA, other, 2);
        quiz("Draft of match", Quiz.Status.draft, categoryA, materialA, 3);
        em.flush();

        List<Quiz> result = quizRepository.findPublishedByMaterialId(materialA.getId());

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTitle()).isEqualTo("Match");
    }

    @Test
    @DisplayName("findPublishedByCategoryId loc dung category, sap xep sortOrder tang dan")
    void findPublishedByCategoryIdOrdered() {
        quiz("A-sort2", Quiz.Status.published, categoryA, materialA, 2);
        quiz("A-sort1", Quiz.Status.published, categoryA, materialA, 1);
        quiz("B-sort1", Quiz.Status.published, categoryB, null, 1);
        quiz("A-draft", Quiz.Status.draft, categoryA, materialA, 3);
        em.flush();

        List<Quiz> result = quizRepository.findPublishedByCategoryId(categoryA.getId());

        assertThat(result).hasSize(2);
        assertThat(result).extracting(Quiz::getTitle)
                .as("sap xep theo sortOrder tang dan")
                .containsExactly("A-sort1", "A-sort2");
    }

    @Test
    @DisplayName("findPublishedByCategoryId khong tra quiz cua category khac")
    void findPublishedByCategoryIdIsolatesCategories() {
        quiz("In A", Quiz.Status.published, categoryA, materialA, 1);
        quiz("In B", Quiz.Status.published, categoryB, null, 1);
        em.flush();

        List<Quiz> result = quizRepository.findPublishedByCategoryId(categoryB.getId());

        assertThat(result).extracting(Quiz::getTitle).containsExactly("In B");
    }

    @Test
    @DisplayName("findByIdWithCategoryAndMaterial fetch ca quan he lazy")
    void findByIdFetchesRelations() {
        Quiz q = quiz("With rel", Quiz.Status.published, categoryA, materialA, 1);
        em.flush();
        em.clear(); // buoc phai fetch lai tu DB, khong lay tu cache

        Optional<Quiz> found = quizRepository.findByIdWithCategoryAndMaterial(q.getId());

        assertThat(found).isPresent();
        // truy cap quan he LAZY sau khi clear — nem LazyInitializationException neu khong fetch
        assertThat(found.get().getCategory().getName()).isEqualTo("Category A");
        assertThat(found.get().getMaterial().getTitle()).isEqualTo("Material A");
    }

    @Test
    @DisplayName("findByStatus tra dung tap trang thai")
    void findByStatus() {
        quiz("P1", Quiz.Status.published, categoryA, materialA, 1);
        quiz("D1", Quiz.Status.draft, categoryA, materialA, 2);
        em.flush();

        assertThat(quizRepository.findByStatus(Quiz.Status.draft))
                .extracting(Quiz::getTitle).containsExactly("D1");
        assertThat(quizRepository.findByStatus(Quiz.Status.published))
                .extracting(Quiz::getTitle).containsExactly("P1");
    }

    @Test
    @DisplayName("deleteByMaterialId chi xoa quiz cua material do")
    void deleteByMaterialId() {
        Material other = em.persist(Material.builder()
                .title("Material B").type(Material.Type.text).category(categoryA).sortOrder(2).build());
        em.flush();

        quiz("ToDelete", Quiz.Status.published, categoryA, materialA, 1);
        quiz("Keep", Quiz.Status.published, categoryA, other, 2);
        em.flush();

        quizRepository.deleteByMaterialId(materialA.getId());
        em.flush();

        assertThat(quizRepository.findAll()).extracting(Quiz::getTitle).containsExactly("Keep");
    }

    @Test
    @DisplayName("quiz khong co category van luu duoc (category nullable)")
    void quizWithoutCategoryAllowed() {
        Quiz q = quiz("No category", Quiz.Status.published, null, null, 1);
        em.flush();
        em.clear();

        assertThat(quizRepository.findById(q.getId())).isPresent();
        assertThat(quizRepository.findById(q.getId()).get().getCategory()).isNull();
    }
}
