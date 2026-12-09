<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kết quả - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="container" style="max-width:700px">

    <div class="result-hero">
        <div style="font-size:3rem;margin-bottom:0.5rem">
            <c:choose>
                <c:when test="${result.score >= 80}">🏆</c:when>
                <c:when test="${result.score >= 50}">👍</c:when>
                <c:otherwise>💪</c:otherwise>
            </c:choose>
        </div>
        <div class="result-score">${result.score}</div>
        <div class="result-score-label">điểm / 100</div>
        <div class="result-stats">
            <div class="result-stat">
                <div class="result-stat-num">${result.correctAnswers}</div>
                <div class="result-stat-label">Câu đúng</div>
            </div>
            <div class="result-stat">
                <div class="result-stat-num">${result.totalQuestions - result.correctAnswers - result.wrongAnswers}</div>
                <div class="result-stat-label">Câu gần đúng</div>
            </div>
            <div class="result-stat">
                <div class="result-stat-num">${result.wrongAnswers}</div>
                <div class="result-stat-label">Câu sai</div>
            </div>
            <div class="result-stat">
                <div class="result-stat-num">${result.totalQuestions}</div>
                <div class="result-stat-label">Tổng câu</div>
            </div>
        </div>
        <div style="margin-top:1rem;font-size:0.875rem;opacity:0.85">
            <c:choose>
                <c:when test="${result.score >= 80}">Xuất sắc! Bạn nắm rất vững kiến thức 🎉</c:when>
                <c:when test="${result.score >= 50}">Tốt! Tiếp tục ôn luyện để đạt điểm cao hơn 💪</c:when>
                <c:otherwise>Hãy ôn lại bài học và thử lại nhé! 📚</c:otherwise>
            </c:choose>
        </div>
    </div>

    <div style="display:flex;gap:0.75rem;justify-content:center;margin-bottom:2rem;flex-wrap:wrap">
        <a href="/user/dashboard" class="btn btn-primary">🏠 Về Dashboard</a>
        <a href="/learn" class="btn btn-outline">📚 Học tiếp</a>
    </div>

    <c:if test="${not empty userAnswersByQuestion}">
        <div class="section-header"><h2>📋 Xem lại đáp án</h2></div>
        <c:forEach var="entry" items="${userAnswersByQuestion}" varStatus="st">
            <c:set var="questionAnswers" value="${entry.value}" />
            <c:set var="question" value="${questionAnswers[0].question}" />
            <c:set var="selectedCount" value="0" />
            <c:set var="correctSelectedCount" value="0" />
            <c:set var="wrongSelectedCount" value="0" />
            <c:set var="correctOptionCount" value="0" />

            <c:forEach var="opt" items="${question.options}">
                <c:if test="${opt.isCorrect}">
                    <c:set var="correctOptionCount" value="${correctOptionCount + 1}" />
                </c:if>
            </c:forEach>

            <c:forEach var="ua" items="${questionAnswers}">
                <c:set var="selectedCount" value="${selectedCount + 1}" />
                <c:choose>
                    <c:when test="${ua.option.isCorrect}">
                        <c:set var="correctSelectedCount" value="${correctSelectedCount + 1}" />
                    </c:when>
                    <c:otherwise>
                        <c:set var="wrongSelectedCount" value="${wrongSelectedCount + 1}" />
                    </c:otherwise>
                </c:choose>
            </c:forEach>

            <c:set var="isFullyCorrect" value="${wrongSelectedCount == 0 && correctSelectedCount == correctOptionCount && selectedCount == correctOptionCount}" />
            <c:set var="isPartialCorrect" value="${wrongSelectedCount == 0 && correctSelectedCount > 0 && correctSelectedCount < correctOptionCount}" />

            <div class="question-card" style="border-left:3px solid ${isFullyCorrect ? 'var(--success)' : (isPartialCorrect ? 'var(--warning)' : 'var(--danger)')}">
                <div class="question-number">
                    Câu ${st.index + 1}
                    <span style="margin-left:0.5rem">
                        ${isFullyCorrect ? '✅ Đúng' : (isPartialCorrect ? '🟡 Gần đúng' : '❌ Sai')}
                    </span>
                </div>
                <div class="question-text">${question.questionText}</div>
                <div class="options-list">
                    <c:forEach var="opt" items="${question.options}">
                        <c:set var="selected" value="false" />
                        <c:forEach var="ua" items="${questionAnswers}">
                            <c:if test="${ua.option.id == opt.id}">
                                <c:set var="selected" value="true" />
                            </c:if>
                        </c:forEach>
                        <div style="display:flex;align-items:center;gap:0.75rem;padding:0.65rem 1rem;border-radius:8px;font-size:0.875rem;
                             border: 1.5px solid ${opt.isCorrect ? (selected && !isFullyCorrect ? '#fcd34d' : '#bbf7d0') : (selected ? '#fecaca' : 'var(--border)')};
                             background: ${opt.isCorrect ? (selected && !isFullyCorrect ? '#fffbeb' : '#f0fdf4') : (selected ? '#fef2f2' : 'transparent')}">
                            <span>${opt.isCorrect ? (selected && !isFullyCorrect ? '🟡' : '✅') : (selected ? '❌' : '○')}</span>
                            <span>${opt.content}</span>
                            <c:if test="${opt.isCorrect && isFullyCorrect}"><span style="margin-left:auto;font-size:0.75rem;color:var(--success);font-weight:600">Đáp án đúng</span></c:if>
                            <c:if test="${opt.isCorrect && selected && !isFullyCorrect}"><span style="margin-left:auto;font-size:0.75rem;color:var(--warning);font-weight:600">Bạn chọn đúng</span></c:if>
                            <c:if test="${opt.isCorrect && !selected && isPartialCorrect}"><span style="margin-left:auto;font-size:0.75rem;color:var(--warning);font-weight:600">Thiếu đáp án đúng</span></c:if>
                            <c:if test="${selected && !opt.isCorrect}"><span style="margin-left:auto;font-size:0.75rem;color:var(--danger);font-weight:600">Bạn chọn sai</span></c:if>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </c:forEach>
    </c:if>
</div>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>