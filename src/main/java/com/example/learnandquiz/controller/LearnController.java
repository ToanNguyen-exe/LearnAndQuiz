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
import com.example.learnandquiz.service.UserMaterialProgressService;
import com.example.learnandquiz.service.SubmissionService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/learn")
public class LearnController {

    private final CategoryRepository categoryRepository;
    private final MaterialService materialService;
    private final CommentService commentService;
    private final QuizService quizService;
    private final UserService userService;
    private final UserMaterialProgressService progressService;
    private final SubmissionService submissionService;

    public LearnController(CategoryRepository categoryRepository, MaterialService materialService,
                           CommentService commentService, QuizService quizService, UserService userService,
                           UserMaterialProgressService progressService, SubmissionService submissionService) {
        this.categoryRepository = categoryRepository;
        this.materialService = materialService;
        this.commentService = commentService;
        this.quizService = quizService;
        this.userService = userService;
        this.progressService = progressService;
        this.submissionService = submissionService;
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

        List<Map<String, Object>> courseData = new ArrayList<>();
        for (Category cat : categories) {
            Map<String, Object> courseMap = new HashMap<>();
            courseMap.put("id", cat.getId());
            courseMap.put("name", cat.getName());

            List<Material> materials;
            if (currentUser != null) {
                materials = materialService.searchVisibleInCategory(cat.getId(), null, currentUser.getId());
            } else {
                materials = materialService.findByCategoryId(cat.getId());
            }
            List<Quiz> quizzes = quizService.findPublishedByCategoryId(cat.getId());
            List<Map<String, Object>> activities = buildSummaryActivities(materials, quizzes);

            courseMap.put("activities", activities);
            courseMap.put("materialCount", materials.size());
            courseMap.put("quizCount", quizzes.size());

            if (currentUser != null) {
                courseMap.put("progressMap", buildProgressMap(currentUser.getId(), activities));
            }

            courseData.add(courseMap);
        }

        model.addAttribute("categories", categories);
        model.addAttribute("courseData", courseData);
        model.addAttribute("search", search);
        return "learn/learn-index";
    }

    private Map<String, Object> toActivityMap(Material m) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", m.getId());
        map.put("title", m.getTitle());
        map.put("type", m.getType().name().toLowerCase());
        map.put("progressKey", "material_" + m.getId());
        map.put("createdAt", m.getCreatedAt());
        map.put("sortOrder", m.getSortOrder() == null ? 0 : m.getSortOrder());
        return map;
    }

    private Map<String, Object> toActivityMap(Quiz q) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", q.getId());
        map.put("title", q.getTitle());
        map.put("type", "quiz");
        map.put("progressKey", "quiz_" + q.getId());
        map.put("createdAt", q.getCreatedAt());
        map.put("sortOrder", q.getSortOrder() == null ? 0 : q.getSortOrder());
        return map;
    }

    private List<Map<String, Object>> buildSummaryActivities(List<Material> materials, List<Quiz> quizzes) {
        List<Map<String, Object>> activities = new ArrayList<>();
        for (Material m : materials) {
            activities.add(toActivityMap(m));
        }
        for (Quiz q : quizzes) {
            activities.add(toActivityMap(q));
        }
        activities.sort((a, b) -> {
            int sortCompare = Integer.compare((Integer) a.get("sortOrder"), (Integer) b.get("sortOrder"));
            if (sortCompare != 0) return sortCompare;
            return ((LocalDateTime) a.get("createdAt")).compareTo((LocalDateTime) b.get("createdAt"));
        });
        return activities;
    }

    private Map<String, Boolean> buildProgressMap(Long userId, List<Map<String, Object>> activities) {
        Map<String, Boolean> progressMap = new HashMap<>();
        for (Map<String, Object> act : activities) {
            String key = (String) act.get("progressKey");
            String type = (String) act.get("type");
            Long id = (Long) act.get("id");
            String dbType = "quiz".equals(type) ? "quiz" : "material";
            progressMap.put(key, progressService.isCompleted(userId, dbType, id));
        }
        return progressMap;
    }

    @GetMapping("/category/{categoryId}")
    public String categoryMaterials(@PathVariable Long categoryId,
                                    @RequestParam(required = false) String search,
                                    @AuthenticationPrincipal UserDetails userDetails,
                                    Model model) {
        User currentUser = userDetails != null ? userService.findByUsername(userDetails.getUsername()) : null;
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy category"));
        List<Material> materials = currentUser != null
                ? materialService.searchVisibleInCategory(categoryId, search, currentUser.getId())
                : materialService.findByCategoryId(categoryId);

        List<Quiz> quizzesInCategory = quizService.findPublishedByCategoryId(category.getId());
        List<Category> categories = categoryRepository.findAll();
        Category nextCategory = null;
        Category prevCategory = null;
        for (int i = 0; i < categories.size(); i++) {
            if (categories.get(i).getId().equals(categoryId)) {
                if (i < categories.size() - 1) {
                    nextCategory = categories.get(i + 1);
                }
                if (i > 0) {
                    prevCategory = categories.get(i - 1);
                }
                break;
            }
        }

        List<Map<String, Object>> activities = buildSummaryActivities(materials, quizzesInCategory);

        model.addAttribute("category", category);
        model.addAttribute("nextCategory", nextCategory);
        model.addAttribute("prevCategory", prevCategory);
        model.addAttribute("materials", materials);
        if (currentUser != null) {
            model.addAttribute("currentUserProgressMap", buildProgressMap(currentUser.getId(), activities));
        }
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
        User currentUser = userDetails != null ? userService.findByUsername(userDetails.getUsername()) : null;
        Material material = materialService.findById(id);
        if (currentUser != null && materialService.isLockedForUser(id, currentUser.getId())) {
            ra.addFlashAttribute("error", "Bạn không có quyền truy cập bài học này.");
            return "redirect:/learn/category/" + material.getCategory().getId();
        }

        List<Material> siblings = currentUser != null
                ? materialService.findVisibleByCategoryId(material.getCategory().getId(), currentUser.getId())
                : materialService.findByCategoryId(material.getCategory().getId());
        List<Quiz> quizzesForMaterial = quizService.findPublishedByMaterialId(material.getId());
        List<Quiz> quizzesInCategory = quizService.findPublishedByCategoryId(material.getCategory().getId());
        List<Comment> comments = commentService.getCommentsByMaterialIdWithUser(material.getId());

        model.addAttribute("material", material);
        model.addAttribute("siblings", siblings);
        model.addAttribute("quizzesForMaterial", quizzesForMaterial);

        List<Map<String, Object>> activities = buildSummaryActivities(siblings, quizzesInCategory);
        model.addAttribute("activities", activities);
        if (currentUser != null) {
            model.addAttribute("currentUserProgressMap", buildProgressMap(currentUser.getId(), activities));
            model.addAttribute("currentSubmission", submissionService.findByUserAndMaterial(currentUser.getId(), material.getId()).orElse(null));
        }
        model.addAttribute("comments", comments);
        model.addAttribute("currentUser", currentUser);
        return "learn/learn-view";
    }

    @PostMapping("/progress")
    @ResponseBody
    public Map<String, Object> updateProgress(@RequestParam String activityType,
                                              @RequestParam Long activityId,
                                              @RequestParam(defaultValue = "true") boolean completed,
                                              @AuthenticationPrincipal UserDetails userDetails) {
        Map<String, Object> result = new HashMap<>();
        if (userDetails == null) {
            result.put("success", false);
            result.put("error", "Chua dang nhap");
            return result;
        }
        if (!"quiz".equals(activityType) && !"material".equals(activityType)) {
            result.put("success", false);
            result.put("error", "activityType khong hop le");
            return result;
        }
        User currentUser = userService.findByUsername(userDetails.getUsername());
        boolean state = progressService.updateProgress(currentUser.getId(), activityType, activityId, completed);
        result.put("success", true);
        result.put("completed", state);
        return result;
    }

    @PostMapping("/material/{id}/submit")
    public String submitMaterial(@PathVariable Long id,
                                 @RequestParam String submissionUrl,
                                 @AuthenticationPrincipal UserDetails userDetails,
                                 RedirectAttributes ra) {
        if (userDetails == null) {
            ra.addFlashAttribute("error", "Vui lòng đăng nhập để nộp bài.");
            return "redirect:/login";
        }

        Material material = materialService.findById(id);
        if (material.getType() != Material.Type.practice && material.getType() != Material.Type.exercise) {
            ra.addFlashAttribute("error", "Bài học này không yêu cầu nộp bài.");
            return "redirect:/learn/material/" + id;
        }

        User currentUser = userService.findByUsername(userDetails.getUsername());
        if (materialService.isLockedForUser(id, currentUser.getId())) {
            ra.addFlashAttribute("error", "Bạn không có quyền nộp bài học này.");
            return "redirect:/learn/category/" + material.getCategory().getId();
        }
        if (submissionUrl == null || submissionUrl.isBlank()) {
            ra.addFlashAttribute("error", "Vui lòng nhập đường dẫn bài làm.");
            return "redirect:/learn/material/" + id;
        }

        submissionService.submit(id, currentUser.getId(), submissionUrl);
        ra.addFlashAttribute("success", "Đã gửi bài làm thành công.");
        return "redirect:/learn/material/" + id;
    }
}
