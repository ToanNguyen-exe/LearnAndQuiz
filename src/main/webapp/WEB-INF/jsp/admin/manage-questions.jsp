<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý câu hỏi - Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>
<div class="admin-layout">
    <%@ include file="/WEB-INF/jsp/common/sidebar.jsp" %>
    <div class="admin-main">
    <div class="breadcrumb">
        <a href="/admin/dashboard">Admin</a><span class="breadcrumb-sep">›</span>
        <a href="/admin/quizzes">Quiz</a><span class="breadcrumb-sep">›</span><span>${quiz.title}</span>
    </div>

    <div class="quiz-header-container">
        <div class="quiz-header-content">
            <div class="quiz-header-title-row">
                <div class="quiz-header-icon">📝</div>
                <h1>Quản lý câu hỏi</h1>
            </div>
            <p>${quiz.title} - ${questions.size()} câu hỏi đã tạo - <span class="badge ${quiz.status == 'published' ? 'badge-success' : 'badge-warning'}">${quiz.status == 'published' ? 'Công khai' : 'Bản nháp'}</span></p>
        </div>
    </div>
    <c:if test="${not empty success}"><div class="alert alert-success">${success}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-error">${error}</div></c:if>

    <div style="display:grid;grid-template-columns:1.4fr 1fr;gap:2rem;align-items:flex-start;margin-top:1rem">
        <!-- DANH SÁCH CÂU HỎI -->
        <div>
            <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:1.2rem;flex-wrap:wrap;gap:0.5rem">
                <div style="display:flex;align-items:center;gap:0.6rem">
                    <div style="width:38px;height:38px;background:var(--primary-bg);border-radius:11px;display:flex;align-items:center;justify-content:center">📋</div>
                    <h2 style="font-size:1rem;font-weight:800;margin:0">Danh sách câu hỏi</h2>
                </div>
                <span style="background:var(--primary-bg);color:var(--primary);font-size:0.7rem;font-weight:800;padding:0.22rem 0.7rem;border-radius:999px">
                    ${questions.size()} câu
                </span>
            </div>
            <c:choose>
                <c:when test="${empty questions}">
                    <div class="empty-state" style="padding:2.5rem 2rem">
                        <span class="empty-state-icon">❓</span>
                        <p style="font-size:0.95rem;margin-bottom:0.3rem">Chưa có câu hỏi nào</p>
                        <p style="font-size:0.8rem;opacity:0.7">Hãy thêm câu hỏi đầu tiên ở bên phải để bắt đầu quiz</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div style="display:grid;gap:0.9rem">
                        <c:forEach var="q" items="${questions}" varStatus="st">
                            <div class="card" style="margin:0;border-radius:14px;padding:1.25rem;animation:fadeIn 0.3s ease-out;background:linear-gradient(135deg,#ffffff 0%,#fafbff 100%)">
                                <div style="display:flex;justify-content:space-between;align-items:flex-start;margin-bottom:0.7rem;padding-bottom:0.7rem;border-bottom:1px solid var(--border-light)">
                                    <span style="width:28px;height:28px;border-radius:8px;background:linear-gradient(135deg,var(--primary),#7c3aed);color:white;font-size:0.7rem;font-weight:800;display:flex;align-items:center;justify-content:center">
                                        ${st.index + 1}
                                    </span>
                                    <form action="/admin/questions/${q.id}/delete" method="post" style="display:inline"
                                          onsubmit="return confirm('Bạn có chắc muốn xóa câu hỏi này không?')">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                        <input type="hidden" name="quizId" value="${quiz.id}">
                                        <button class="btn btn-sm btn-danger" style="display:inline-flex;align-items:center;gap:0.3rem;padding:0.3rem 0.8rem;font-size:0.75rem">
                                             Xóa
                                        </button>
                                    </form>
                                </div>
                                <p style="font-weight:600;font-size:0.92rem;margin-bottom:0.8rem;line-height:1.5;color:var(--text)">
                                    <span style="display:inline-flex;align-items:center;margin-right:0.45rem;background:${q.questionType == 'single' ? '#eff6ff' : '#f5f3ff'};color:${q.questionType == 'single' ? '#2563eb' : '#7c3aed'};font-size:0.65rem;font-weight:800;padding:0.15rem 0.5rem;border-radius:999px">
                                        ${q.questionType == 'single' ? 'Chọn 1' : 'Chọn nhiều'}
                                    </span>
                                    ${q.questionText}
                                    <c:if test="${not empty q.imageUrl}">
                                        <br><img src="${q.imageUrl}" style="max-width:200px;border-radius:9px;border:1px solid var(--border);margin-top:0.5rem">
                                    </c:if>
                                </p>
                                <div style="display:flex;flex-direction:column;gap:0.35rem">
                                    <c:forEach var="opt" items="${q.options}" varStatus="optSt">
                                        <div style="display:flex;align-items:center;gap:0.5rem;padding:0.45rem 0.65rem;border-radius:9px;background:${opt.isCorrect ? '#f0fdf4' : 'var(--bg-alt)'};border:1.5px solid ${opt.isCorrect ? '#bbf7d0' : 'var(--border)'};transition:all 0.15s">
                                            <span style="width:18px;height:18px;border-radius:50%;background:${opt.isCorrect ? '#22c55e' : 'var(--border)'};display:flex;align-items:center;justify-content:center;font-size:0.65rem;font-weight:800;color:${opt.isCorrect ? 'white' : 'var(--text-muted)'}">
                                                ${opt.isCorrect ? '✓' : ''}
                                            </span>
                                            <span style="font-size:0.8rem;font-weight:${opt.isCorrect ? '600' : '400'}">${opt.content}</span>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <div>
            <div class="section-header"><h2>Thêm câu hỏi mới</h2></div>
            <div class="card card-quiz" style="padding:1.5rem">
                <form action="/admin/quizzes/${quiz.id}/questions/add" method="post" style="display:grid;gap:1.25rem">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <div>
                        <label style="display:block;font-size:0.8rem;font-weight:700;margin-bottom:0.5rem;color:var(--text)">
                            <span style="color:var(--danger)">*</span> Nội dung câu hỏi
                        </label>
                        <textarea name="questionText" class="form-control" rows="3" required placeholder="Nhập câu hỏi của bạn..." style="font-size:0.9rem">${not empty questionText ? questionText : ''}</textarea>
                        <c:if test="${not empty errors.questionText}"><div class="error-message">${errors.questionText}</div></c:if>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr;gap:0.8rem">
                        <div>
                            <label style="display:block;font-size:0.8rem;font-weight:600;margin-bottom:0.4rem;color:var(--text-muted)">URL hình ảnh (tùy chọn)</label>
                            <input type="text" name="imageUrl" class="form-control" placeholder="https://..." style="font-size:0.8rem" value="${not empty imageUrl ? imageUrl : ''}">
                        </div>
                        <input type="hidden" name="points" value="1">
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:0.8rem">
                        <div>
                            <label style="display:block;font-size:0.8rem;font-weight:700;margin-bottom:0.5rem;color:var(--text)">
                                <span style="color:var(--danger)">*</span> Loại câu hỏi
                            </label>
                            <select name="questionType" id="questionType" class="form-control" style="font-size:0.9rem">
                                <option value="multiple" ${questionType == 'multiple' ? 'selected' : ''}>Chọn nhiều đáp án</option>
                                <option value="single" ${questionType == 'single' ? 'selected' : ''}>Chọn 1 đáp án</option>
                            </select>
                        </div>
                        <div style="display:flex;align-items:flex-end">
                            <p id="questionTypeHint" style="font-size:0.75rem;color:var(--text-muted);margin:0;line-height:1.5">
                                Câu này cho phép chọn một hoặc nhiều đáp án đúng.
                            </p>
                        </div>
                    </div>

                    <div>
                        <label style="display:block;font-size:0.8rem;font-weight:700;margin-bottom:0.6rem;color:var(--text)">
                            <span style="color:var(--danger)">*</span> Đáp án đúng
                        </label>
                        <c:forEach begin="1" end="4" var="i">
                            <c:set var="currentOptContent" value="${not empty optionContents ? optionContents[i-1] : ''}" />
                            <c:set var="isCurrentOptCorrect" value="false" />
                            <c:if test="${not empty correctOptions}">
                                <c:forEach var="corrIdx" items="${correctOptions}">
                                    <c:if test="${corrIdx == i}"><c:set var="isCurrentOptCorrect" value="true" /></c:if>
                                </c:forEach>
                            </c:if>

                            <div style="display:flex;align-items:center;gap:0.7rem;padding:0.6rem 0;transition:all 0.15s" class="option-input-wrapper">
                                <input type="checkbox" name="correctOption" value="${i}" class="correct-option-input" style="width:18px;height:18px;accent-color:var(--success)" ${isCurrentOptCorrect ? 'checked' : ''}>
                                <span style="display:inline-flex;align-items:center;justify-content:center;width:30px;height:22px;border-radius:6px;background:var(--bg-alt);color:var(--text-muted);font-size:0.75rem;font-weight:700">A${i}</span>
                                <input type="text" name="optionContent" class="form-control"
                                       placeholder="Nội dung đáp án..." required value="${currentOptContent}">
                            </div>
                        </c:forEach>
                        <div id="correctOptionClientError" class="error-message" style="display:none;margin-top:0.5rem"></div>
                        <c:if test="${not empty errors.options}"><div class="error-message">${errors.options}</div></c:if>
                        <c:if test="${not empty errors.correctOption}"><div class="error-message">${errors.correctOption}</div></c:if>
                        <p id="correctOptionHint" style="font-size:0.7rem;color:var(--text-muted);margin-top:0.4rem;margin-left:38px">
                            Tick vào ô cạnh đáp án để đánh dấu đúng.
                        </p>
                    </div>

                    <button type="submit" class="btn btn-primary btn-block" style="padding:0.75rem 1.2rem;font-size:0.92rem">
                        + Thêm câu hỏi mới
                    </button>
                </form>
                <form action="/admin/quizzes/${quiz.id}/publish" method="post" style="margin-top:0.75rem">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                    <button type="submit" class="btn btn-success btn-block" style="padding:0.75rem 1.2rem;font-size:0.92rem;text-align:center" ${empty questions ? 'disabled' : ''}>
                        Hoàn thành & Công khai Quiz
                    </button>
                    <c:if test="${empty questions}">
                        <p style="font-size:0.7rem;color:var(--danger);text-align:center;margin-top:0.4rem">Cần ít nhất 1 câu hỏi để công khai.</p>
                    </c:if>
                </form>
            </div>
        </div>
    </div>
    </div>
</div>
<script>
    document.addEventListener('DOMContentLoaded', function() {
        const typeSelect = document.getElementById('questionType');
        const typeHint = document.getElementById('questionTypeHint');
        const correctInputs = document.querySelectorAll('.correct-option-input');
        const correctHint = document.getElementById('correctOptionHint');
        const clientError = document.getElementById('correctOptionClientError');
        const form = typeSelect.closest('form');

        function showError(msg) {
            clientError.textContent = msg;
            clientError.style.display = 'block';
        }

        function hideError() {
            clientError.style.display = 'none';
        }

        function updateInputs() {
            const isSingle = typeSelect.value === 'single';
            if (isSingle) {
                typeHint.textContent = 'Người dùng chỉ được chọn duy nhất 1 đáp án đúng.';
                correctHint.textContent = 'Chọn 1 đáp án đúng duy nhất.';
                let firstFound = false;
                correctInputs.forEach(function(input) {
                    if (input.checked) {
                        if (!firstFound) firstFound = true;
                        else input.checked = false;
                    }
                });
            } else {
                typeHint.textContent = 'Người dùng có thể chọn một hoặc nhiều đáp án đúng.';
                correctHint.textContent = 'Tick vào các ô cạnh đáp án đúng.';
            }
        }

        typeSelect.addEventListener('change', updateInputs);
        correctInputs.forEach(function(input) {
            input.addEventListener('change', function() {
                hideError();
                if (typeSelect.value === 'single' && this.checked) {
                    correctInputs.forEach(function(other) {
                        if (other !== input) other.checked = false;
                    });
                }
            });
        });

        form.addEventListener('submit', function(e) {
            hideError();
            const questionText = form.querySelector('textarea[name="questionText"]').value.trim();
            const optionInputs = Array.from(form.querySelectorAll('input[name="optionContent"]'));
            const filledOptions = optionInputs.filter(function(input) { return input.value.trim() !== ''; });
            const checkedInputs = Array.from(correctInputs).filter(function(input) { return input.checked; });

            if (!questionText) {
                showError('Vui lòng nhập nội dung câu hỏi.');
                e.preventDefault();
                return;
            }
            if (filledOptions.length < 2) {
                showError('Vui lòng nhập ít nhất 2 đáp án.');
                e.preventDefault();
                return;
            }

            const blankChecked = checkedInputs.some(function(input) {
                const optionInput = input.closest('.option-input-wrapper').querySelector('input[name="optionContent"]');
                return optionInput.value.trim() === '';
            });

            if (blankChecked) {
                showError('Đáp án đúng không được để trống nội dung.');
                e.preventDefault();
                return;
            }

            if (typeSelect.value === 'single' && checkedInputs.length !== 1) {
                showError('Vui lòng chọn đúng 1 đáp án đúng cho loại câu hỏi này.');
                e.preventDefault();
                return;
            }
            if (typeSelect.value === 'multiple' && checkedInputs.length < 1) {
                showError('Vui lòng chọn ít nhất 1 đáp án đúng.');
                e.preventDefault();
            }
        });

        updateInputs(); // Initial call
    });
</script>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
