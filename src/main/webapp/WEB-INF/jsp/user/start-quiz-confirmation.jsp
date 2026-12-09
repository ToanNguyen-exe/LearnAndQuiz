<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bắt đầu làm bài - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="container">
    <div class="quiz-header" style="text-align:center;margin-bottom:2rem">
        <h1>${quiz.title}</h1>
        <div style="color:var(--text-hint);font-size:1.1rem;line-height:1;">•</div>
        <p style="color:var(--text-muted);margin-top:0.75rem">Hãy kiểm tra thông tin bài quiz trước khi bắt đầu.</p>
    </div>

    <div class="question-card" style="max-width:720px;margin:0 auto">
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:1rem;margin-bottom:1.5rem">
            <div style="background:#f8fafc;border-radius:14px;padding:1rem;text-align:center">
                <div style="font-size:1.5rem;font-weight:800;color:var(--primary)">${quiz.timeLimit}</div>
                <div style="font-size:0.85rem;color:var(--text-muted);font-weight:600">Phút làm bài</div>
            </div>
            <div style="background:#f8fafc;border-radius:14px;padding:1rem;text-align:center">
                <div style="font-size:1.5rem;font-weight:800;color:var(--primary)">${quiz.questions.size()}</div>
                <div style="font-size:0.85rem;color:var(--text-muted);font-weight:600">Câu hỏi</div>
            </div>
        </div>

        <h3 style="font-size:1.1rem;font-weight:700;margin-bottom:0.75rem">Lưu ý trước khi bắt đầu</h3>
        <ul style="color:var(--text-muted);line-height:1.8;margin-bottom:1.5rem;padding-left:1.25rem">
            <li>Thời gian sẽ bắt đầu tính ngay sau khi bạn nhấn nút "Bắt đầu làm bài".</li>
            <li>Hãy đọc kỹ từng câu hỏi và chọn đáp án phù hợp.</li>
            <li>Sau khi nộp bài, bạn sẽ không thể sửa lại đáp án.</li>
        </ul>

        <form action="/user/quiz/${quiz.id}/begin" method="post" style="display:flex;gap:0.75rem;justify-content:center;flex-wrap:wrap">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <a href="/user/dashboard" class="btn btn-secondary">Quay lại</a>
            <button type="submit" class="btn btn-primary btn-lg">Bắt đầu làm bài</button>
        </form>
    </div>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
