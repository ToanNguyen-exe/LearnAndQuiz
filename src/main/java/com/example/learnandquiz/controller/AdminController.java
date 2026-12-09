
package com.example.learnandquiz.controller;

import com.example.learnandquiz.dto.DriveFileResponse;
import com.example.learnandquiz.entity.*;
import com.example.learnandquiz.repository.CategoryRepository;
import com.example.learnandquiz.service.GoogleDriveService;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.QuizService;
import com.example.learnandquiz.service.SubmissionService;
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
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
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
    private final SubmissionService submissionService;

    public AdminController(UserService userService, QuizService quizService,
                           MaterialService materialService, CategoryRepository categoryRepository,
                           GoogleDriveService googleDriveService, SubmissionService submissionService) {
        this.userService = userService;
        this.quizService = quizService;
        this.materialService = materialService;
        this.categoryRepository = categoryRepository;
        this.googleDriveService = googleDriveService;
        this.submissionService = submissionService;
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
        return "admin/manage-materials";
    }

    @GetMapping("/reorder")
    public String reorderPage(Model model) {
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("categoryActivities", buildAdminCategoryActivities());
        return "admin/reorder-activities";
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
                                 @RequestParam(required = false) String videoUrl,
                                 @RequestParam(required = false) MultipartFile file,
                                 @RequestParam(defaultValue = "auto") String materialType,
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

        boolean isVideoLink = "video_link".equals(materialType);
        if (!isVideoLink && (file == null || file.isEmpty())) {
            bindingResult.rejectValue("fileUrl", "file.required", "Vui lòng chọn một file bài học hoặc nhập URL video.");
        } else if (isVideoLink && (videoUrl == null || videoUrl.isBlank())) {
            bindingResult.rejectValue("fileUrl", "video.url.required", "Vui lòng nhập URL video.");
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
            if (isVideoLink) {
                String embedUrl = toVideoEmbedUrl(videoUrl);
                material.setType(Material.Type.video_link);
                material.setFileUrl(embedUrl);
                material.setPreviewUrl(embedUrl);
            } else {
                if (!file.isEmpty()) {
                    applyDriveFile(material, file);
                    if ("practice".equals(materialType)) {
                        material.setType(Material.Type.practice);
                    } else if ("exercise".equals(materialType)) {
                        material.setType(Material.Type.exercise);
                    } else {
                        material.setType(detectMaterialType(file));
                    }
                }
            }
        } catch (Exception e) {
            bindingResult.rejectValue("fileUrl", "file.upload.error", "Lỗi khi xử lý bài học: " + e.getMessage());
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
                               @RequestParam(required = false) String videoUrl,
                               @RequestParam(required = false) MultipartFile file,
                               @RequestParam(defaultValue = "auto") String materialType,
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
            boolean isVideoLink = "video_link".equals(materialType);
            if (isVideoLink) {
                String embedUrl = toVideoEmbedUrl(videoUrl);
                material.setType(Material.Type.video_link);
                material.setFileUrl(embedUrl);
                material.setPreviewUrl(embedUrl);
            } else if (file != null && !file.isEmpty()) {
                applyDriveFile(material, file);
                if ("practice".equals(materialType)) {
                    material.setType(Material.Type.practice);
                } else if ("exercise".equals(materialType)) {
                    material.setType(Material.Type.exercise);
                } else {
                    material.setType(detectMaterialType(file));
                }
            } else {
                Material existing = materialService.findById(id);
                material.setFileUrl(existing.getFileUrl());
                material.setPreviewUrl(existing.getPreviewUrl());
                material.setDriveFileId(existing.getDriveFileId());
                material.setFileSize(existing.getFileSize());
                material.setType(existing.getType());
            }
        } catch (Exception e) {
            bindingResult.rejectValue("fileUrl", "file.upload.error", "Lỗi khi xử lý bài học: " + e.getMessage());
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

    @PostMapping("/materials/{id}/sort-order")
    public String updateMaterialSortOrder(@PathVariable Long id,
                                          @RequestParam Integer sortOrder,
                                          RedirectAttributes ra) {
        materialService.updateSortOrder(id, sortOrder);
        ra.addFlashAttribute("success", "Cập nhật thứ tự thành công!");
        return "redirect:/admin/materials";
    }

    @PostMapping("/activities/reorder")
    public String reorderActivities(@RequestParam List<String> activityKeys,
                                    RedirectAttributes ra) {
        for (int i = 0; i < activityKeys.size(); i++) {
            String[] parts = activityKeys.get(i).split(":");
            Long id = Long.valueOf(parts[1]);
            if ("material".equals(parts[0])) {
                materialService.updateSortOrder(id, i + 1);
            } else if ("quiz".equals(parts[0])) {
                quizService.updateSortOrder(id, i + 1);
            }
        }
        ra.addFlashAttribute("success", "Đã cập nhật thứ tự bài học và quiz!");
        return "redirect:/admin/reorder";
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
                             @RequestParam(required = false) Long categoryId,
                             @RequestParam(required = false) Long materialId,
                             @RequestParam(defaultValue = "medium") String difficulty,
                             @RequestParam(required = false) Integer timeLimit,
                             @RequestParam(defaultValue = "quiz") String activityType,
                             @AuthenticationPrincipal UserDetails userDetails,
                             Model model,
                             RedirectAttributes ra) {
        Map<String, String> errors = new HashMap<>();
        if (title == null || title.isBlank()) errors.put("title", "Tiêu đề không được để trống");
        if (categoryId == null) errors.put("categoryId", "Vui lòng chọn danh mục");
        if (timeLimit == null || timeLimit <= 0) errors.put("timeLimit", "Thời gian làm bài phải lớn hơn 0");

        if (!errors.isEmpty()) {
            model.addAttribute("errors", errors);
            model.addAttribute("quiz", Quiz.builder()
                    .title(title)
                    .description(description)
                    .timeLimit(timeLimit)
                    .difficulty(Quiz.Difficulty.valueOf(difficulty))
                    .activityType(Quiz.ActivityType.valueOf(activityType))
                    .build());
            model.addAttribute("categoryId", categoryId);
            model.addAttribute("materialId", materialId);
            model.addAttribute("categories", categoryRepository.findAll());
            model.addAttribute("materials", materialService.findAll());
            model.addAttribute("difficulties", Quiz.Difficulty.values());
            model.addAttribute("activityTypes", Quiz.ActivityType.values());
            return "admin/create-quiz";
        }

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
                           @RequestParam String title,
                           @RequestParam(required = false) String description,
                           @RequestParam(required = false) Long categoryId,
                           @RequestParam(required = false) Long materialId,
                           @RequestParam(defaultValue = "medium") String difficulty,
                           @RequestParam(required = false) Integer timeLimit,
                           @RequestParam(defaultValue = "quiz") String activityType,
                           Model model,
                           RedirectAttributes ra) {
        Map<String, String> errors = new HashMap<>();
        if (title == null || title.isBlank()) errors.put("title", "Tiêu đề không được để trống");
        if (categoryId == null) errors.put("categoryId", "Vui lòng chọn danh mục");
        if (timeLimit == null || timeLimit <= 0) errors.put("timeLimit", "Thời gian làm bài phải lớn hơn 0");

        if (!errors.isEmpty()) {
            model.addAttribute("errors", errors);
            Quiz quiz = quizService.findById(id);
            quiz.setTitle(title);
            quiz.setDescription(description);
            quiz.setTimeLimit(timeLimit);
            model.addAttribute("quiz", quiz);
            model.addAttribute("categories", categoryRepository.findAll());
            model.addAttribute("materials", materialService.findAll());
            model.addAttribute("difficulties", Quiz.Difficulty.values());
            model.addAttribute("activityTypes", Quiz.ActivityType.values());
            return "admin/edit-quiz";
        }

        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Category không tồn tại"));
        Material material = null;
        if (materialId != null) {
            material = materialService.findById(materialId);
            if (material.getCategory() == null || !material.getCategory().getId().equals(category.getId())) {
                throw new IllegalArgumentException("Bài học không thuộc danh mục đã chọn");
            }
        }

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
                .difficulty(difficultyEnum)
                .timeLimit(safeTimeLimit)
                .activityType(activityTypeEnum)
                .build();

        quizService.updateQuiz(id, quiz);
        ra.addFlashAttribute("success", "Cập nhật quiz thành công!");
        return "redirect:/admin/quizzes";
    }

    @PostMapping("/quizzes/{id}/publish")
    public String publishQuiz(@PathVariable Long id, RedirectAttributes ra) {
        try {
            quizService.publishQuiz(id);
            ra.addFlashAttribute("success", "Đã hoàn thành và công khai quiz!");
            return "redirect:/admin/quizzes";
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
            return "redirect:/admin/quizzes/" + id + "/questions";
        }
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
        if (questionText == null || questionText.isBlank()) {
            ra.addFlashAttribute("error", "Vui lòng nhập nội dung câu hỏi.");
            return "redirect:/admin/quizzes/" + quizId + "/questions";
        }

        Question.QuestionType parsedType;
        try {
            parsedType = Question.QuestionType.valueOf(questionType.toLowerCase(Locale.ROOT));
        } catch (Exception e) {
            parsedType = Question.QuestionType.multiple;
        }

        java.util.Set<Integer> correctSet = new java.util.HashSet<>();
        if (correctIndexes != null) {
            for (Integer idx : correctIndexes) {
                correctSet.add(idx - 1);
            }
        }

        Map<String, String> errors = new HashMap<>();
        java.util.List<QuestionOption> options = new java.util.ArrayList<>();
        for (int i = 0; i < optionContents.length; i++) {
            boolean hasContent = optionContents[i] != null && !optionContents[i].isBlank();
            if (correctSet.contains(i) && !hasContent) {
                errors.put("options", "Đáp án đúng không được để trống nội dung.");
                break;
            }
            if (!hasContent) continue;
            options.add(QuestionOption.builder()
                    .content(optionContents[i].trim())
                    .isCorrect(correctSet.contains(i))
                    .sortOrder(i)
                    .build());
        }

        long correctCount = options.stream().filter(opt -> Boolean.TRUE.equals(opt.getIsCorrect())).count();
        if (errors.isEmpty()) {
            if (options.size() < 2) {
                errors.put("options", "Vui lòng nhập ít nhất 2 đáp án.");
            } else if (parsedType == Question.QuestionType.single && correctCount != 1) {
                errors.put("correctOption", "Câu chọn 1 đáp án phải có đúng 1 đáp án đúng.");
            } else if (parsedType == Question.QuestionType.multiple && correctCount < 1) {
                errors.put("correctOption", "Câu chọn nhiều đáp án phải có ít nhất 1 đáp án đúng.");
            }
        }

        if (!errors.isEmpty()) {
            ra.addFlashAttribute("errors", errors);
            ra.addFlashAttribute("questionText", questionText);
            ra.addFlashAttribute("imageUrl", imageUrl);
            ra.addFlashAttribute("questionType", questionType);
            ra.addFlashAttribute("optionContents", optionContents);
            ra.addFlashAttribute("correctOptions", correctIndexes);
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

    @GetMapping("/submissions")
    public String viewSubmissions(Model model) {
        model.addAttribute("submissions", submissionService.findAll());
        return "admin/manage-submissions";
    }

    @PostMapping("/submissions/{id}/evaluate")
    public String evaluateSubmission(@PathVariable Long id,
                                     @RequestParam(required = false) String feedback,
                                     RedirectAttributes ra) {
        submissionService.evaluate(id, feedback);
        ra.addFlashAttribute("success", "Đã lưu đánh giá bài nộp.");
        return "redirect:/admin/submissions";
    }

    private void applyDriveFile(Material material, MultipartFile file) throws Exception {
        DriveFileResponse uploadedFile = googleDriveService.uploadFile(file);
        material.setFileUrl(uploadedFile.getFileUrl());
        material.setPreviewUrl(uploadedFile.getPreviewUrl());
        material.setDriveFileId(uploadedFile.getFileId());
        material.setFileSize(uploadedFile.getFileSize());
    }

    private String toVideoEmbedUrl(String url) {
        if (url == null) return null;
        String trimmed = url.trim();
        if (trimmed.contains("youtube.com/embed/") || trimmed.contains("player.vimeo.com/video/")) {
            return trimmed;
        }
        if (trimmed.contains("youtube.com/watch")) {
            int index = trimmed.indexOf("v=");
            if (index >= 0) {
                String videoId = trimmed.substring(index + 2).split("[&?#]")[0];
                return "https://www.youtube.com/embed/" + videoId;
            }
        }
        if (trimmed.contains("youtu.be/")) {
            String videoId = trimmed.substring(trimmed.indexOf("youtu.be/") + 9).split("[&?#]")[0];
            return "https://www.youtube.com/embed/" + videoId;
        }
        if (trimmed.contains("vimeo.com/")) {
            String videoId = trimmed.substring(trimmed.lastIndexOf('/') + 1).split("[&?#]")[0];
            return "https://player.vimeo.com/video/" + videoId;
        }
        return trimmed;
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

    private List<Map<String, Object>> buildAdminCategoryActivities() {
        List<Category> categories = categoryRepository.findAll();
        List<Map<String, Object>> result = new ArrayList<>();

        for (Category cat : categories) {
            Map<String, Object> catMap = new HashMap<>();
            catMap.put("id", cat.getId());
            catMap.put("name", cat.getName());

            List<Material> materials = materialService.findByCategoryId(cat.getId());
            List<Quiz> quizzes = quizService.findAll(); // Simple filter for now
            List<Quiz> catQuizzes = quizzes.stream()
                    .filter(q -> q.getCategory() != null && q.getCategory().getId().equals(cat.getId()))
                    .collect(Collectors.toList());

            List<Map<String, Object>> activities = new ArrayList<>();
            for (Material m : materials) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", m.getId());
                map.put("key", "material:" + m.getId());
                map.put("title", m.getTitle());
                map.put("type", m.getType().name().toLowerCase());
                map.put("sortOrder", m.getSortOrder());
                activities.add(map);
            }
            for (Quiz q : catQuizzes) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", q.getId());
                map.put("key", "quiz:" + q.getId());
                map.put("title", q.getTitle());
                map.put("type", "quiz");
                map.put("sortOrder", q.getSortOrder());
                activities.add(map);
            }

            activities.sort(Comparator.comparingInt(a -> a.get("sortOrder") == null ? 0 : (Integer) a.get("sortOrder")));
            catMap.put("activities", activities);
            result.add(catMap);
        }
        return result;
    }
}
