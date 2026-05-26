 package com.example.learnandquiz.controller;

import com.example.learnandquiz.dto.CommentResponse;
import com.example.learnandquiz.entity.Category;
import com.example.learnandquiz.entity.Comment;
import com.example.learnandquiz.entity.Material;
import com.example.learnandquiz.entity.Quiz;
import com.example.learnandquiz.entity.User;
import com.example.learnandquiz.repository.CategoryRepository;
import com.example.learnandquiz.service.MaterialService;
import com.example.learnandquiz.service.CommentService;
import com.example.learnandquiz.service.QuizService;
import com.example.learnandquiz.service.UserService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.stream.Collectors;

@Controller
@RequestMapping("/learn")
public class LearnController {

    private final CategoryRepository categoryRepository;
    private final MaterialService materialService;
    private final CommentService commentService;
    private final QuizService quizService;
    private final UserService userService;

    public LearnController(CategoryRepository categoryRepository, MaterialService materialService,
                           CommentService commentService, QuizService quizService, UserService userService) {
        this.categoryRepository = categoryRepository;
        this.materialService = materialService;
        this.commentService = commentService;
        this.quizService = quizService;
        this.userService = userService;
    }

    @GetMapping
    public String learnHome(@RequestParam(required = false) String search,
                           @AuthenticationPrincipal UserDetails userDetails,
                           Model model) {
        List<Category> categories = categoryRepository.findAll();
        User currentUser = null;
        if (userDetails != null) {
            currentUser = userService.findByUsername(userDetails.getUsername());
        }

        java.util.List<java.util.Map<String, Object>> courseData = new java.util.ArrayList<>();
        for (Category cat : categories) {
            java.util.Map<String, Object> courseMap = new java.util.HashMap<>();
            courseMap.put("id", cat.getId());
            courseMap.put("name", cat.getName());

            List<Material> materials;
            if (currentUser != null) {
                materials = materialService.searchVisibleInCategory(cat.getId(), null, currentUser.getId());
            } else {
                materials = materialService.findByCategoryId(cat.getId());
            }
            List<Quiz> quizzes = quizService.findPublishedByCategoryId(cat.getId());

            java.util.List<java.util.Map<String, Object>> activities = new java.util.ArrayList<>();
            for (Material m : materials) {
                java.util.Map<String, Object> map = new java.util.HashMap<>();
                map.put("id", m.getId());
                map.put("title", m.getTitle());
                map.put("type", "material");
                map.put("createdAt", m.getCreatedAt());
                activities.add(map);
            }
            for (Quiz q : quizzes) {
                java.util.Map<String, Object> map = new java.util.HashMap<>();
                map.put("id", q.getId());
                map.put("title", q.getTitle());
                map.put("type", "quiz");
                map.put("createdAt", q.getCreatedAt());
                activities.add(map);
            }

            activities.sort((a, b) -> ((java.time.LocalDateTime) a.get("createdAt")).compareTo((java.time.LocalDateTime) b.get("createdAt")));

            courseMap.put("activities", activities);
            courseMap.put("materialCount", materials.size());
            courseMap.put("quizCount", quizzes.size());
            courseData.add(courseMap);
        }

        model.addAttribute("categories", categories);
        model.addAttribute("courseData", courseData);
        model.addAttribute("search", search);
        return "learn/learn-index";
    }

    @GetMapping("/category/{categoryId}")
    public String categoryMaterials(@PathVariable Long categoryId,
                                    @RequestParam(required = false) String search,
                                    @AuthenticationPrincipal UserDetails userDetails,
                                    Model model) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy category"));
        List<Material> materials = materialService.searchVisibleInCategory(categoryId, search, currentUser.getId());

        List<Quiz> quizzesInCategory = quizService.findPublishedByCategoryId(category.getId());

        java.util.List<java.util.Map<String, Object>> activities = new java.util.ArrayList<>();
        for (Material m : materials) {
            java.util.Map<String, Object> map = new java.util.HashMap<>();
            map.put("type", "material");
            map.put("data", m);
            map.put("createdAt", m.getCreatedAt());
            activities.add(map);
        }
        for (Quiz q : quizzesInCategory) {
            java.util.Map<String, Object> map = new java.util.HashMap<>();
            map.put("type", "quiz");
            map.put("data", q);
            map.put("createdAt", q.getCreatedAt());
            activities.add(map);
        }

        activities.sort((a, b) -> ((java.time.LocalDateTime) a.get("createdAt")).compareTo((java.time.LocalDateTime) b.get("createdAt")));

        model.addAttribute("category", category);
        model.addAttribute("materials", materials);
        model.addAttribute("search", search);
        model.addAttribute("allActivities", activities);
        model.addAttribute("currentUser", currentUser);
        return "learn/learn-category";
    }

    @GetMapping("/material/{id}")
    public String viewMaterial(@PathVariable Long id,
                               @AuthenticationPrincipal UserDetails userDetails,
                               Model model,
                               RedirectAttributes ra) {
        User currentUser = userService.findByUsername(userDetails.getUsername());
        Material material = materialService.findById(id);
        if (materialService.isLockedForUser(id, currentUser.getId())) {
            ra.addFlashAttribute("error", "Bạn không có quyền truy cập bài học này.");
            return "redirect:/learn/category/" + material.getCategory().getId();
        }

        if (material.getContent() == null || material.getContent().isBlank()) {
            try {
                materialService.extractAndSaveContent(id);
                material = materialService.findById(id);
            } catch (Exception e) {
            }
        }

        List<Material> siblings = materialService.findVisibleByCategoryId(material.getCategory().getId(), currentUser.getId());
        List<Comment> comments = commentService.getCommentsByMaterialIdWithUser(material.getId());

        model.addAttribute("material", material);
        model.addAttribute("siblings", siblings);
        model.addAttribute("comments", comments);
        model.addAttribute("currentUser", currentUser);
        return "learn/learn-view";
    }
}
