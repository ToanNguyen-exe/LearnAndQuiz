<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>${quiz.title} - QuizApp</title>
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="container">
    <div class="quiz-header">
        <h1>${quiz.title}</h1>
        <div class="quiz-timer" id="timer" style="margin-top:0.75rem;margin-bottom: 0.5rem">
            ⏱ Thời gian còn lại: <span id="time-display">${quiz.timeLimit}:00</span>
        </div>
    </div>

    <form action="/user/quiz/submit" method="post" id="quiz-form">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <input type="hidden" name="sessionId" value="${sessionId}"/>

        <c:forEach var="question" items="${quiz.questions}" varStatus="st">
            <div class="question-card">
                <div class="question-number">Câu ${st.index + 1}</div>
                <div class="question-text">${question.questionText}</div>

                <c:if test="${not empty question.imageUrl}">
                    <img src="${question.imageUrl}" alt="Question image" class="question-image"/>
                </c:if>

                <div style="font-size:0.75rem;color:var(--text-muted);margin-bottom:0.75rem;font-weight:600">
                    ${question.questionType == 'single' ? 'Chọn 1 đáp án' : 'Chọn một hoặc nhiều đáp án'}
                </div>
                <c:if test="${question.questionType == 'multiple'}">
                    <div style="font-size:0.72rem;color:#d97706;background:#fffbeb;border:1px solid #fde68a;border-radius:8px;padding:0.45rem 0.7rem;margin-bottom:0.75rem;line-height:1.45">
                        Lưu ý: Câu hỏi này có thể có nhiều đáp án đúng, hãy chọn tất cả đáp án phù hợp.
                    </div>
                </c:if>

                <div class="options-list">
                    <c:forEach var="option" items="${question.options}">
                        <label class="option-label ${question.questionType == 'single' ? '' : 'option-label-checkbox'}">
                            <input type="${question.questionType == 'single' ? 'radio' : 'checkbox'}" name="answer_${question.id}" value="${option.id}">
                            <span class="option-content">${option.content}</span>
                        </label>
                    </c:forEach>
                </div>
            </div>
        </c:forEach>

        <div class="submit-section">
            <%-- Nút mở modal --%>
            <button type="button" class="btn btn-success btn-lg"
                    onclick="document.getElementById('confirmModal').style.display='flex'">
                 Nộp bài
            </button>
        </div>

        <div id="confirmModal"
             style="display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:999;align-items:center;justify-content:center;">
            <div style="background:white;border-radius:16px;padding:2rem;max-width:400px;width:90%;box-shadow:0 20px 60px rgba(0,0,0,0.3);">
                <h3 style="font-size:1.1rem;font-weight:700;margin-bottom:0.75rem">📝 Xác nhận nộp bài</h3>
                <p style="color:#64748b;font-size:0.9rem;margin-bottom:1.5rem">Bạn có chắc muốn nộp bài không? Sau khi
                    nộp sẽ không thể sửa đáp án.</p>
                <div style="display:flex;gap:0.75rem;justify-content:flex-end">
                    <button type="button" class="btn btn-secondary"
                            onclick="document.getElementById('confirmModal').style.display='none'">
                        Hủy
                    </button>
                    <button type="button" class="btn btn-success"
                            onclick="document.getElementById('quiz-form').submit()">
                        Nộp bài
                    </button>
                </div>
            </div>
        </div>
    </form>
</div>

<script src="/js/quiz-logic.js"></script>
<script>
    var timeLimit = ${quiz.timeLimit} * 60;
    startTimer(timeLimit, document.getElementById('time-display'), document.getElementById('quiz-form'));
</script>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
