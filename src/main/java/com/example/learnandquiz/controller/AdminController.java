
package com.example.learnandquiz.controller;

import com.example.learnandquiz.dto.DriveFileResponse;
import com.example.learnandquiz.entity.*;
import com.example.learnandquiz.repository.CategoryRepository;
import com.example.learnandquiz.service.GoogleDriveService;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.QuizService;
import com.example.learnandquiz.service.UserService;
import jakarta.validation.Valid;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.io.IOException;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Controller
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final UserService userService;
    private final QuizService quizService;
    private final MaterialService materialService;
    private final CategoryRepository categoryRepository;
    private final GoogleDriveService googleDriveService;

    public AdminController(UserService userService, QuizService quizService,
                           MaterialService materialService, CategoryRepository categoryRepository,
                           GoogleDriveService googleDriveService) {
        this.userService = userService;
        this.quizService = quizService;
        this.materialService = materialService;
        this.categoryRepository = categoryRepository;
        this.googleDriveService = googleDriveService;
    }

    @GetMapping({"/", "/dashboard"})
    public String dashboard(Model model) {
        model.addAttribute("totalUsers", userService.findAll().size());
        model.addAttribute("totalQuizzes", quizService.findAll().size());
        model.addAttribute("totalMaterials", materialService.findAll().size());
        model.addAttribute("totalSessions", quizService.getAllSessions().size());
        model.addAttribute("recentResults", quizService.getAllResults());
        return "admin/dashboard";
    }

    @GetMapping("/users")
    public String manageUsers(Model model) {
        model.addAttribute("users", userService.findAll());
        return "admin/manage-users";
    }

    @PostMapping("/users/{id}/toggle")
    public String toggleUser(@PathVariable Long id, RedirectAttributes ra) {
        userService.toggleActive(id);
        ra.addFlashAttribute("message", "Cập nhật trạng thái thành công");
        return "redirect:/admin/users";
    }

    @PostMapping("/users/{id}/delete")
    public String deleteUser(@PathVariable Long id, RedirectAttributes ra) {
        userService.deleteUser(id);
        ra.addFlashAttribute("message", "Xóa người dùng thành công");
        return "redirect:/admin/users";
    }

    @GetMapping("/users/{userId}/materials")
    public String manageUserMaterialLocks(@PathVariable Long userId, Model model) {
        User user = userService.findById(userId);
        Set<Long> lockedMaterialIds = materialService.getLockedMaterialIds(userId);
        model.addAttribute("user", user);
        model.addAttribute("materials", materialService.findAll());
        model.addAttribute("lockedMaterialIds", lockedMaterialIds);
        return "admin/manage-user-material-locks";
    }

    @PostMapping("/users/{userId}/materials/{materialId}/lock")
    public String lockMaterialForUser(@PathVariable Long userId,
                                      @PathVariable Long materialId,
                                      RedirectAttributes ra) {
        materialService.lockForUser(materialId, userId);
        ra.addFlashAttribute("message", "Đã khóa bài học cho người dùng");
        return "redirect:/admin/users/" + userId + "/materials";
    }

    @PostMapping("/users/{userId}/materials/{materialId}/unlock")
    public String unlockMaterialForUser(@PathVariable Long userId,
                                        @PathVariable Long materialId,
                                        RedirectAttributes ra) {
        materialService.unlockForUser(materialId, userId);
        ra.addFlashAttribute("message", "Đã mở khóa bài học cho người dùng");
        return "redirect:/admin/users/" + userId + "/materials";
    }


    @GetMapping("/materials")
    public String manageMaterials(Model model) {
        model.addAttribute("materials", materialService.findAll());
        model.addAttribute("categories", categoryRepository.findAll());
        return "admin/manage-materials";
    }

    @GetMapping("/materials/create")
    public String createMaterialForm(Model model) {
        model.addAttribute("material", new Material());
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("types", Material.Type.values());
        return "admin/create-material";
    }

    @PostMapping("/materials/create")
    public String createMaterial(@Valid @ModelAttribute Material material,
                                 BindingResult bindingResult,
                                 @RequestParam(required = false) Long categoryId,
                                 @RequestParam("file") MultipartFile file,
                                 @AuthenticationPrincipal UserDetails userDetails,
                                 Model model,
                                 RedirectAttributes ra) {
        Category category = null;
        if (categoryId == null) {
            bindingResult.rejectValue("category", "category.required", "Vui lòng chọn danh mục");
        } else {
            category = categoryRepository.findById(categoryId)
                    .orElseThrow(() -> new IllegalArgumentException("Category không tồn tại"));
        }

        if (file.isEmpty()) {
            bindingResult.rejectValue("fileUrl", "file.required", "Vui lòng chọn một file bài học.");
        }

        User uploader = userService.findByUsername(userDetails.getUsername());
        material.setCategory(category);
        material.setUploadedBy(uploader);
        if (bindingResult.hasErrors()) {
            model.addAttribute("material", material);
            model.addAttribute("errors", getFieldErrors(bindingResult));
            model.addAttribute("categories", categoryRepository.findAll());
            model.addAttribute("types", Material.Type.values());
            return "admin/create-material";
        }

        try {
            applyDriveFile(material, file);
            material.setType(detectMaterialType(file));
        } catch (Exception e) {
            bindingResult.rejectValue("fileUrl", "file.upload.error", "Lỗi khi tải file lên Google Drive: " + e.getMessage());
            model.addAttribute("material", material);
            model.addAttribute("errors", getFieldErrors(bindingResult));
            model.addAttribute("categories", categoryRepository.findAll());
            model.addAttribute("types", Material.Type.values());
            return "admin/create-material";
        }

        materialService.create(material);
        ra.addFlashAttribute("success", "Tạo bài học thành công!");
        return "redirect:/admin/materials";
    }

    @GetMapping("/materials/{id}/edit")
    public String editMaterialForm(@PathVariable Long id, Model model) {
        model.addAttribute("material", materialService.findById(id));
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("types", Material.Type.values());
        return "admin/edit-material";
    }

    @PostMapping("/materials/{id}/edit")
    public String editMaterial(@PathVariable Long id,
                               @Valid @ModelAttribute Material material,
                               BindingResult bindingResult,
                               @RequestParam(required = false) Long categoryId,
                               @RequestParam("file") MultipartFile file,
                               Model model,
                               RedirectAttributes ra) {
        Category category = null;
        if (categoryId == null) {
            bindingResult.rejectValue("category", "category.required", "Vui lòng chọn danh mục");
        } else {
            category = categoryRepository.findById(categoryId)
                    .orElseThrow(() -> new IllegalArgumentException("Category không tồn tại"));
        }
        material.setCategory(category);
        if (bindingResult.hasErrors()) {
            model.addAttribute("material", material);
            model.addAttribute("errors", getFieldErrors(bindingResult));
            model.addAttribute("categories", categoryRepository.findAll());
            model.addAttribute("types", Material.Type.values());
            return "admin/edit-material";
        }

        try {
            if (!file.isEmpty()) {
                applyDriveFile(material, file);
                material.setType(detectMaterialType(file));
            } else {
                Material existing = materialService.findById(id);
                material.setFileUrl(existing.getFileUrl());
                material.setPreviewUrl(existing.getPreviewUrl());
                material.setDriveFileId(existing.getDriveFileId());
                material.setFileSize(existing.getFileSize());
                material.setType(existing.getType());
            }
        } catch (Exception e) {
            bindingResult.rejectValue("fileUrl", "file.upload.error", "Lỗi khi tải file lên Google Drive: " + e.getMessage());
            model.addAttribute("material", material);
            model.addAttribute("errors", getFieldErrors(bindingResult));
            model.addAttribute("categories", categoryRepository.findAll());
            model.addAttribute("types", Material.Type.values());
            return "admin/edit-material";
        }

        materialService.update(id, material);
        ra.addFlashAttribute("success", "Cập nhật bài học thành công!");
        return "redirect:/admin/materials";
    }

    @PostMapping("/materials/{id}/delete")
    public String deleteMaterial(@PathVariable Long id, RedirectAttributes ra) {
        materialService.delete(id);
        ra.addFlashAttribute("success", "Xóa bài học thành công!");
        return "redirect:/admin/materials";
    }


    @GetMapping("/quizzes")
    public String manageQuizzes(Model model) {
        model.addAttribute("quizzes", quizService.findAll());
        return "admin/manage-quizzes";
    }

    @GetMapping("/quizzes/create")
    public String createQuizForm(Model model) {
        model.addAttribute("quiz", new Quiz());
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("materials", materialService.findAll());
        model.addAttribute("difficulties", Quiz.Difficulty.values());
        model.addAttribute("activityTypes", Quiz.ActivityType.values());
        return "admin/create-quiz";
    }

    @PostMapping("/quizzes/create")
    public String createQuiz(@RequestParam String title,
                             @RequestParam(required = false) String description,
                             @RequestParam Long categoryId,
                             @RequestParam(required = false) Long materialId,
                             @RequestParam(defaultValue = "medium") String difficulty,
                             @RequestParam(defaultValue = "30") Integer timeLimit,
                             @RequestParam(defaultValue = "quiz") String activityType,
                             @AuthenticationPrincipal UserDetails userDetails,
                             RedirectAttributes ra) {
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Category không tồn tại"));
        Material material = null;
        if (materialId != null) {
            material = materialService.findById(materialId);
            if (material.getCategory() == null || !material.getCategory().getId().equals(category.getId())) {
                throw new IllegalArgumentException("Bài học không thuộc danh mục đã chọn");
            }
        }
        User creator = userService.findByUsername(userDetails.getUsername());

        Quiz.Difficulty difficultyEnum;
        try {
            difficultyEnum = Quiz.Difficulty.valueOf(difficulty.toLowerCase(Locale.ROOT));
        } catch (Exception e) {
            difficultyEnum = Quiz.Difficulty.medium;
        }

        Quiz.ActivityType activityTypeEnum;
        try {
            activityTypeEnum = Quiz.ActivityType.valueOf(activityType.toLowerCase(Locale.ROOT));
        } catch (Exception e) {
            activityTypeEnum = Quiz.ActivityType.quiz;
        }

        int safeTimeLimit = (timeLimit == null || timeLimit < 1) ? 30 : Math.min(timeLimit, 180);

        Quiz quiz = Quiz.builder()
                .title(title)
                .description(description)
                .category(category)
                .material(material)
                .createdBy(creator)
                .difficulty(difficultyEnum)
                .timeLimit(safeTimeLimit)
                .activityType(activityTypeEnum)
                .build();

        Quiz saved = quizService.createQuiz(quiz);
        ra.addFlashAttribute("success", "Tạo quiz thành công! Thêm câu hỏi ngay.");
        return "redirect:/admin/quizzes/" + saved.getId() + "/questions";
    }

    @GetMapping("/quizzes/{id}/edit")
    public String editQuizForm(@PathVariable Long id, Model model) {
        model.addAttribute("quiz", quizService.findById(id));
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("materials", materialService.findAll());
        model.addAttribute("difficulties", Quiz.Difficulty.values());
        model.addAttribute("activityTypes", Quiz.ActivityType.values());
        return "admin/edit-quiz";
    }

    @PostMapping("/quizzes/{id}/edit")
    public String editQuiz(@PathVariable Long id,
                           @ModelAttribute Quiz quiz,
                           @RequestParam Long categoryId,
                           @RequestParam(required = false) Long materialId,
                           @RequestParam(defaultValue = "quiz") String activityType,
                           RedirectAttributes ra) {
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Category không tồn tại"));
        Material material = null;
        if (materialId != null) {
            material = materialService.findById(materialId);
            if (material.getCategory() == null || !material.getCategory().getId().equals(category.getId())) {
                throw new IllegalArgumentException("Bài học không thuộc danh mục đã chọn");
            }
        }
        quiz.setCategory(category);
        quiz.setMaterial(material);
        quiz.setActivityType(Quiz.ActivityType.valueOf(activityType.toLowerCase(Locale.ROOT)));
        quizService.updateQuiz(id, quiz);
        ra.addFlashAttribute("success", "Cập nhật quiz thành công!");
        return "redirect:/admin/quizzes";
    }

    @PostMapping("/quizzes/{id}/publish")
    public String publishQuiz(@PathVariable Long id, RedirectAttributes ra) {
        quizService.publishQuiz(id);
        ra.addFlashAttribute("success", "Đã xuất bản quiz!");
        return "redirect:/admin/quizzes";
    }

    @PostMapping("/quizzes/{id}/unpublish")
    public String unpublishQuiz(@PathVariable Long id, RedirectAttributes ra) {
        quizService.unpublishQuiz(id);
        ra.addFlashAttribute("success", "Đã chuyển về nháp!");
        return "redirect:/admin/quizzes";
    }

    @PostMapping("/quizzes/{id}/delete")
    public String deleteQuiz(@PathVariable Long id, RedirectAttributes ra) {
        quizService.deleteQuiz(id);
        ra.addFlashAttribute("success", "Đã xóa quiz!");
        return "redirect:/admin/quizzes";
    }


    @GetMapping("/quizzes/{quizId}/questions")
    public String manageQuestions(@PathVariable Long quizId, Model model) {
        model.addAttribute("quiz", quizService.findById(quizId));
        model.addAttribute("questions", quizService.getQuestionsByQuiz(quizId));
        return "admin/manage-questions";
    }

    @PostMapping("/quizzes/{quizId}/questions/add")
    public String addQuestion(@PathVariable Long quizId,
                              @RequestParam String questionText,
                              @RequestParam(required = false) String imageUrl,
                              @RequestParam(defaultValue = "1") Integer points,
                              @RequestParam(defaultValue = "multiple") String questionType,
                              @RequestParam("optionContent") String[] optionContents,
                              @RequestParam(value = "correctOption", required = false) java.util.List<Integer> correctIndexes,
                              RedirectAttributes ra) {
        Question.QuestionType parsedType;
        try {
            parsedType = Question.QuestionType.valueOf(questionType.toLowerCase(Locale.ROOT));
        } catch (Exception e) {
            parsedType = Question.QuestionType.multiple;
        }

        java.util.Set<Integer> correctSet = correctIndexes == null
                ? java.util.Collections.emptySet()
                : new java.util.HashSet<>(correctIndexes);

        java.util.List<QuestionOption> options = new java.util.ArrayList<>();
        for (int i = 0; i < optionContents.length; i++) {
            if (optionContents[i] == null || optionContents[i].isBlank()) continue;
            options.add(QuestionOption.builder()
                    .content(optionContents[i].trim())
                    .isCorrect(correctSet.contains(i))
                    .sortOrder(i)
                    .build());
        }

        long correctCount = options.stream().filter(opt -> Boolean.TRUE.equals(opt.getIsCorrect())).count();
        if (options.size() < 2) {
            ra.addFlashAttribute("error", "Vui lòng nhập ít nhất 2 đáp án.");
            return "redirect:/admin/quizzes/" + quizId + "/questions";
        }
        if (parsedType == Question.QuestionType.single && correctCount != 1) {
            ra.addFlashAttribute("error", "Câu chọn 1 đáp án phải có đúng 1 đáp án đúng.");
            return "redirect:/admin/quizzes/" + quizId + "/questions";
        }
        if (parsedType == Question.QuestionType.multiple && correctCount < 1) {
            ra.addFlashAttribute("error", "Câu chọn nhiều đáp án phải có ít nhất 1 đáp án đúng.");
            return "redirect:/admin/quizzes/" + quizId + "/questions";
        }

        Question question = Question.builder()
                .questionText(questionText)
                .imageUrl(imageUrl)
                .points(points == null || points < 1 ? 1 : points)
                .questionType(parsedType)
                .options(options)
                .build();
        quizService.addQuestion(quizId, question);
        ra.addFlashAttribute("success", "Thêm câu hỏi thành công!");
        return "redirect:/admin/quizzes/" + quizId + "/questions";
    }

    @PostMapping("/questions/{questionId}/delete")
    public String deleteQuestion(@PathVariable Long questionId,
                                 @RequestParam Long quizId,
                                 RedirectAttributes ra) {
        quizService.deleteQuestion(questionId);
        ra.addFlashAttribute("success", "Xóa câu hỏi thành công!");
        return "redirect:/admin/quizzes/" + quizId + "/questions";
    }


    @GetMapping("/results")
    public String viewResults(Model model) {
        model.addAttribute("results", quizService.getAllResults());
        model.addAttribute("quizStats", quizService.getQuizStats());
        model.addAttribute("userStats", quizService.getUserStats());
        return "admin/manage-results";
    }

    private void applyDriveFile(Material material, MultipartFile file) throws Exception {
        DriveFileResponse uploadedFile = googleDriveService.uploadFile(file);
        material.setFileUrl(uploadedFile.getFileUrl());
        material.setPreviewUrl(uploadedFile.getPreviewUrl());
        material.setDriveFileId(uploadedFile.getFileId());
        material.setFileSize(uploadedFile.getFileSize());
    }

    private Material.Type detectMaterialType(MultipartFile file) {
        String originalFileName = file.getOriginalFilename() == null ? "" : file.getOriginalFilename().toLowerCase(Locale.ROOT);
        String contentType = file.getContentType() == null ? "" : file.getContentType().toLowerCase(Locale.ROOT);
        if (originalFileName.endsWith(".pdf") || contentType.equals("application/pdf")) return Material.Type.pdf;
        if (contentType.startsWith("video/") || originalFileName.matches(".*\\.(mp4|webm|ogg|mov|avi|mkv)$")) return Material.Type.video;
        if (contentType.startsWith("image/") || originalFileName.matches(".*\\.(png|jpe?g|gif|webp|svg|bmp)$")) return Material.Type.image;
        if (contentType.startsWith("text/") || originalFileName.matches(".*\\.(txt|md|csv|json|xml|html|css|js|java|sql)$")) return Material.Type.text;
        if (originalFileName.matches(".*\\.(doc|docx|xls|xlsx|ppt|pptx)$")) return Material.Type.office;
        return Material.Type.other;
    }

    private Map<String, String> getFieldErrors(BindingResult bindingResult) {
        return bindingResult.getFieldErrors().stream()
                .collect(Collectors.toMap(FieldError::getField, FieldError::getDefaultMessage, (first, second) -> first));
    }
}
