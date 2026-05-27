package com.example.learnandquiz.controller;

import com.example.learnandquiz.entity.*;
import com.example.learnandquiz.repository.CategoryRepository;
import com.example.learnandquiz.repository.UserAnswerRepository;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.QuizService;
import com.example.learnandquiz.service.UserService;
import com.example.learnandquiz.service.FileStorageService;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.*;

@Controller
@RequestMapping("/user")
public class UserController {

    private final QuizService quizService;
    private final UserService userService;
    private final CategoryRepository categoryRepository;
    private final MaterialService materialService;
    private final UserAnswerRepository userAnswerRepository;
    private final FileStorageService fileStorageService;

    public UserController(QuizService quizService, UserService userService,
                          CategoryRepository categoryRepository,
                          MaterialService materialService,
                          UserAnswerRepository userAnswerRepository,
                          FileStorageService fileStorageService) {
        this.quizService = quizService;
        this.userService = userService;
        this.categoryRepository = categoryRepository;
        this.materialService = materialService;
        this.userAnswerRepository = userAnswerRepository;
        this.fileStorageService = fileStorageService;
    }

    @GetMapping("/dashboard")
    public String dashboard(@AuthenticationPrincipal UserDetails userDetails, Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        model.addAttribute("quizzes", quizService.findAllPublished());
        model.addAttribute("sessions", quizService.getSessionsByUser(currentUser.getId()));
        model.addAttribute("currentUser", currentUser);
        model.addAttribute("categories", categoryRepository.findAll());
        return "user/dashboard";
    }

    @GetMapping("/quiz/{id}/start")
    public String startQuiz(@PathVariable Long id,
                            @AuthenticationPrincipal UserDetails userDetails,
                            Model model) {
        Quiz quiz = quizService.findById(id);
        if (quiz.getStatus() != Quiz.Status.published) {
            throw new AccessDeniedException("Quiz chưa được xuất bản.");
        }

        User currentUser = userService.findByUsername(userDetails.getUsername());
        if (quiz.getMaterial() != null && materialService.isLockedForUser(quiz.getMaterial().getId(), currentUser.getId())) {
            throw new AccessDeniedException("Bạn không có quyền làm quiz của bài học này.");
        }

        model.addAttribute("quiz", quiz);
        return "user/start-quiz-confirmation";
    }

    @PostMapping("/quiz/{id}/begin")
    public String beginQuiz(@PathVariable Long id,
                            @AuthenticationPrincipal UserDetails userDetails,
                            Model model) {
        Quiz quiz = quizService.findById(id);
        if (quiz.getStatus() != Quiz.Status.published) {
            throw new AccessDeniedException("Quiz chưa được xuất bản.");
        }

        User currentUser = userService.findByUsername(userDetails.getUsername());
        if (quiz.getMaterial() != null && materialService.isLockedForUser(quiz.getMaterial().getId(), currentUser.getId())) {
            throw new AccessDeniedException("Bạn không có quyền làm quiz của bài học này.");
        }

        QuizSession session = quizService.startSession(id, currentUser.getId());
        model.addAttribute("quiz", quiz);
        model.addAttribute("sessionId", session.getId());
        return "user/take-quiz";
    }

    @PostMapping("/quiz/submit")
    public String submitQuiz(@RequestParam Long sessionId,
                             @RequestParam MultiValueMap<String, String> params,
                             @AuthenticationPrincipal UserDetails userDetails) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        Map<Long, List<Long>> answers = new HashMap<>();
        params.forEach((key, values) -> {
            if (key.startsWith("answer_")) {
                Long questionId = Long.parseLong(key.replace("answer_", ""));
                List<Long> optionIds = values.stream()
                        .map(Long::parseLong)
                        .toList();
                answers.put(questionId, optionIds);
            }
        });
        Result result = quizService.submitQuiz(sessionId, answers, currentUser.getId());
        return "redirect:/user/result/" + result.getId();
    }

    @GetMapping("/result/{resultId}")
    public String viewResult(@PathVariable Long resultId,
                             @AuthenticationPrincipal UserDetails userDetails,
                             Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        Result result = quizService.getResultById(resultId);
        if (result.getSession() == null
                || result.getSession().getUser() == null
                || !Objects.equals(result.getSession().getUser().getId(), currentUser.getId())) {
            throw new AccessDeniedException("Bạn không có quyền xem kết quả này.");
        }

        List<UserAnswer> userAnswers = userAnswerRepository.findBySessionId(result.getSession().getId());

        Map<Long, List<UserAnswer>> userAnswersByQuestion = new LinkedHashMap<>();
        userAnswers.forEach(answer -> userAnswersByQuestion
                .computeIfAbsent(answer.getQuestion().getId(), ignored -> new ArrayList<>())
                .add(answer));

        model.addAttribute("result", result);
        model.addAttribute("userAnswers", userAnswers);
        model.addAttribute("userAnswersByQuestion", userAnswersByQuestion);
        return "user/result";
    }

    @GetMapping("/search")
    public String search(@RequestParam(required = false) String keyword,
                         @RequestParam(required = false) Long categoryId,
                         @AuthenticationPrincipal UserDetails userDetails,
                         Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        List<Material> materials;
        if (categoryId != null) {
            materials = materialService.searchVisibleInCategory(categoryId, keyword, currentUser.getId());
        } else {
            materials = materialService.searchVisible(keyword, currentUser.getId());
        }
        model.addAttribute("materials", materials);
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("keyword", keyword);
        model.addAttribute("selectedCategoryId", categoryId);
        return "user/search";
    }

    @GetMapping("/profile")
    public String profile(@AuthenticationPrincipal UserDetails userDetails, Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        model.addAttribute("user", currentUser);
        return "user/profile";
    }

    @PostMapping("/profile/update")
    public String updateProfile(@AuthenticationPrincipal UserDetails userDetails,
                                @RequestParam String fullName,
                                @RequestParam String email,
                                @RequestParam(required = false) String currentPassword,
                                Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        try {
            userService.updateProfile(currentUser.getId(), fullName, email, currentPassword);
            model.addAttribute("successMessage", "Cập nhật hồ sơ thành công!");
        } catch (IllegalArgumentException e) {
            model.addAttribute("errorMessage", e.getMessage());
        }
        currentUser = userService.findById(currentUser.getId());
        model.addAttribute("user", currentUser);
        return "user/profile";
    }

    @PostMapping("/profile/change-password")
    public String changePassword(@AuthenticationPrincipal UserDetails userDetails,
                                 @RequestParam String currentPassword,
                                 @RequestParam String newPassword,
                                 @RequestParam String confirmPassword,
                                 Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        try {
            if (!newPassword.equals(confirmPassword)) {
                throw new IllegalArgumentException("Mật khẩu mới không khớp");
            }
            userService.changePassword(currentUser.getId(), currentPassword, newPassword);
            model.addAttribute("successMessage", "Đổi mật khẩu thành công!");
        } catch (IllegalArgumentException e) {
            model.addAttribute("errorMessage", e.getMessage());
        }
        model.addAttribute("user", currentUser);
        return "user/profile";
    }

    @PostMapping("/profile/avatar")
    public String updateAvatar(@AuthenticationPrincipal UserDetails userDetails,
                               @RequestParam String avatarUrl,
                               Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        userService.updateAvatar(currentUser.getId(), avatarUrl);
        model.addAttribute("successMessage", "Cập nhật ảnh đại diện thành công!");
        currentUser = userService.findById(currentUser.getId());
        model.addAttribute("user", currentUser);
        return "user/profile";
    }

    @PostMapping("/profile/background")
    public String updateBackground(@AuthenticationPrincipal UserDetails userDetails,
                                   @RequestParam String backgroundUrl,
                                   Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        userService.updateBackground(currentUser.getId(), backgroundUrl);
        model.addAttribute("successMessage", "Cập nhật ảnh nền thành công!");
        currentUser = userService.findById(currentUser.getId());
        model.addAttribute("user", currentUser);
        return "user/profile";
    }

    @PostMapping("/profile/avatar-upload")
    public String uploadAvatar(@AuthenticationPrincipal UserDetails userDetails,
                               @RequestParam("avatarFile") MultipartFile file,
                               Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        try {
            String avatarUrl = fileStorageService.saveAvatar(file);
            userService.updateAvatar(currentUser.getId(), avatarUrl);
            model.addAttribute("successMessage", "Cập nhật ảnh đại diện thành công!");
        } catch (IOException e) {
            model.addAttribute("errorMessage", "Lỗi khi lưu file: " + e.getMessage());
        } catch (IllegalArgumentException e) {
            model.addAttribute("errorMessage", e.getMessage());
        }
        currentUser = userService.findById(currentUser.getId());
        model.addAttribute("user", currentUser);
        return "user/profile";
    }

    @PostMapping("/profile/background-upload")
    public String uploadBackground(@AuthenticationPrincipal UserDetails userDetails,
                                   @RequestParam("backgroundFile") MultipartFile file,
                                   Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        try {
            String backgroundUrl = fileStorageService.saveBackground(file);
            userService.updateBackground(currentUser.getId(), backgroundUrl);
            model.addAttribute("successMessage", "Cập nhật ảnh nền thành công!");
        } catch (IOException e) {
            model.addAttribute("errorMessage", "Lỗi khi lưu file: " + e.getMessage());
        } catch (IllegalArgumentException e) {
            model.addAttribute("errorMessage", e.getMessage());
        }
        currentUser = userService.findById(currentUser.getId());
        model.addAttribute("user", currentUser);
        return "user/profile";
    }
}
