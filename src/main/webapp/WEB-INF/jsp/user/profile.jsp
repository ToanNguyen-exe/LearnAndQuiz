<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ sơ cá nhân - LearnAndQuiz</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="/css/main.css">
    <style>
        .profile-container {
            max-width: 900px;
            margin: 2rem auto;
            padding: 0 1rem;
        }
        .profile-card {
            background: var(--bg);
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
        }
        .profile-header {
            color: white;
            padding: 2rem;
            text-align: center;
            background: var(--primary);
            background-size: cover;
            background-position: center;
        }
        .profile-avatar-wrapper {
            position: relative;
            width: 120px;
            height: 120px;
            margin: -60px auto 1rem;
            border-radius: 50%;
            border: 4px solid var(--bg);
            background: var(--bg-alt);
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .profile-avatar-wrapper img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .profile-body {
            padding: 2rem;
        }
        .form-group {
            margin-bottom: 1.5rem;
        }
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 500;
            color: var(--text);
        }
        .form-control {
            width: 100%;
            padding: 0.75rem;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            background: var(--bg);
            color: var(--text);
            font-family: inherit;
            transition: border-color 0.2s;
        }
        .form-control:focus {
            outline: none;
            border-color: var(--primary);
        }
        .file-input-label {
            display: block;
            padding: 0.75rem;
            border: 2px dashed var(--border);
            border-radius: 8px;
            text-align: center;
            cursor: pointer;
            background: var(--bg-alt);
            color: var(--text-muted);
            font-weight: 500;
            transition: all 0.2s;
        }
        .file-input-label:hover {
            border-color: var(--primary);
            color: var(--primary);
        }
        .tab-buttons {
            display: flex;
            gap: 0;
            margin-bottom: 1rem;
            border-bottom: 2px solid var(--border);
        }
        .tab-btn {
            flex: 1;
            padding: 0.75rem;
            border: none;
            background: transparent;
            color: var(--text-muted);
            cursor: pointer;
            font-weight: 500;
            border-bottom: 3px solid transparent;
            transition: all 0.2s;
            text-align: center;
        }
        .tab-btn.active {
            color: var(--primary);
            border-bottom-color: var(--primary);
        }
        .tab-content {
            display: none;
        }
        .tab-content.active {
            display: block;
        }
        .grid-2 {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 2rem;
        }
        @media (max-width: 768px) {
            .grid-2 {
                grid-template-columns: 1fr;
            }
        }
        .security-card {
            background: var(--bg);
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
            margin-bottom: 1rem;
        }
        .security-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1.1rem 1.4rem;
            transition: background 0.15s;
        }
        .security-row + .security-row {
            border-top: 1px solid var(--border);
        }
        .security-row:hover {
            background: var(--bg-alt);
        }
        .row-left {
            display: flex;
            align-items: center;
            gap: 0.85rem;
            min-width: 0;
        }
        .row-icon {
            width: 36px;
            height: 36px;
            border-radius: 9px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.9rem;
            flex-shrink: 0;
            background: var(--bg-alt);
            color: var(--primary);
            border: 1px solid var(--border);
        }
        .row-title {
            font-weight: 600;
            font-size: 0.9rem;
            color: var(--text);
        }
        .row-sub {
            font-size: 0.78rem;
            color: var(--text-muted);
            margin-top: 2px;
            max-width: 220px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }
        .btn-edit {
            flex-shrink: 0;
            padding: 0.38rem 0.9rem;
            font-size: 0.8rem;
            font-weight: 600;
            font-family: inherit;
            border: 1.5px solid var(--border);
            border-radius: 7px;
            background: var(--bg);
            color: var(--primary);
            cursor: pointer;
            transition: all 0.17s;
        }
        .btn-edit:hover {
            background: var(--bg-alt);
            border-color: var(--primary);
        }
        .modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, 0.4);
            backdrop-filter: blur(4px);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1rem;
            z-index: 100;
            opacity: 0;
            pointer-events: none;
            transition: opacity 0.22s ease;
        }
        .modal-overlay.open {
            opacity: 1;
            pointer-events: all;
        }
        .modal {
            background: var(--bg);
            border-radius: 12px;
            width: 100%;
            max-width: 420px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.15);
            transform: translateY(16px);
            transition: transform 0.25s, opacity 0.22s;
            opacity: 0;
            overflow: hidden;
            border: 1px solid var(--border);
        }
        .modal-overlay.open .modal {
            transform: translateY(0);
            opacity: 1;
        }
        .modal-head {
            padding: 1.25rem 1.5rem;
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
        }
        .modal-title {
            font-size: 1rem;
            font-weight: 700;
            color: var(--text);
        }
        .modal-subtitle {
            font-size: 0.75rem;
            color: var(--text-muted);
            margin-top: 2px;
        }
        .btn-close {
            background: none;
            border: none;
            font-size: 1.25rem;
            cursor: pointer;
            color: var(--text-muted);
            padding: 0;
            line-height: 1;
        }
        .modal-body {
            padding: 1.5rem;
            display: flex;
            flex-direction: column;
            gap: 1.25rem;
        }
        .field label {
            display: block;
            font-size: 0.85rem;
            font-weight: 600;
            margin-bottom: 0.5rem;
        }
        .pwd-wrap {
            position: relative;
        }
        .pwd-toggle {
            position: absolute;
            right: 0.75rem;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            color: var(--text-muted);
            padding: 0.25rem;
        }
        .strength-wrap {
            margin-top: 0.5rem;
        }
        .strength-bar-row {
            display: flex;
            gap: 4px;
            margin-bottom: 0.25rem;
        }
        .strength-seg {
            flex: 1;
            height: 3px;
            border-radius: 2px;
            background: var(--border);
        }
        .strength-seg.filled-weak { background: #ef4444; }
        .strength-seg.filled-ok { background: #f97316; }
        .strength-seg.filled-good { background: #eab308; }
        .strength-seg.filled-strong { background: #22c55e; }
        .strength-label {
            font-size: 0.7rem;
            color: var(--text-muted);
        }
        .field-err {
            font-size: 0.75rem;
            color: #ef4444;
            display: none;
            margin-top: 0.25rem;
        }
        .field-err.show {
            display: block;
        }
        .divider {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            color: var(--text-muted);
            font-size: 0.75rem;
            margin: 0.5rem 0;
        }
        .divider::before, .divider::after {
            content: '';
            flex: 1;
            height: 1px;
            background: var(--border);
        }
        .modal-foot {
            padding: 1rem 1.5rem 1.5rem;
            display: flex;
            gap: 0.75rem;
        }
        .btn-cancel {
            flex: 1;
            padding: 0.75rem;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            background: var(--bg);
            color: var(--text-muted);
            font-weight: 600;
            cursor: pointer;
        }
        .btn-save {
            flex: 2;
            padding: 0.75rem;
            border: none;
            border-radius: 8px;
            background: var(--primary);
            color: white;
            font-weight: 700;
            cursor: pointer;
        }
        .image-preview {
            width: 100%;
            max-width: 180px;
            height: 180px;
            border-radius: 8px;
            object-fit: cover;
            margin-top: 0.75rem;
            border: 1px solid var(--border);
        }
        .preview-container {
            text-align: center;
        }
    </style>
</head>
<body>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="profile-container">
    <div class="profile-card">
        <div class="profile-header" style="${not empty user.backgroundUrl ? 'background-image:url(' : ''}${not empty user.backgroundUrl ? user.backgroundUrl : ''}${not empty user.backgroundUrl ? ');' : ''}">
            <h1 style="margin:0;font-size:1.5rem"></h1>
        </div>

        <div class="profile-avatar-wrapper">
            <c:choose>
                <c:when test="${not empty user.avatarUrl}">
                    <img src="${user.avatarUrl}" alt="Avatar">
                </c:when>
                <c:otherwise>
                    <div style="color:var(--text-muted);font-size:0.9rem">Chưa có ảnh</div>
                </c:otherwise>
            </c:choose>
        </div>

        <div class="profile-body">
            <c:if test="${not empty successMessage}">
                <div class="alert alert-success" style="margin-bottom:1.5rem">Cập nhật thành công</div>
            </c:if>
            <c:if test="${not empty errorMessage}">
                <div class="alert alert-error" style="margin-bottom:1.5rem">${errorMessage}</div>
            </c:if>

            <div class="grid-2">
                <div>
                    <h3 style="margin-top:0;margin-bottom:1.5rem;border-bottom:2px solid var(--primary);display:inline-block;padding-bottom:0.25rem;font-size:1.1rem">Thông tin tài khoản</h3>

                    <div class="form-group">
                        <label>Tên đăng nhập</label>
                        <input type="text" class="form-control" value="${user.username}" disabled style="background:var(--bg-alt)">
                    </div>

                    <div class="form-group">
                        <label for="fullName">Họ và tên</label>
                        <div style="display:flex;gap:0.5rem">
                            <input type="text" class="form-control" value="${user.fullName}" disabled style="background:var(--bg-alt);flex:1">
                            <button type="button" class="btn-edit" onclick="document.getElementById('editFullName').style.display='block'">Sửa</button>
                        </div>
                    </div>

                    <div style="margin-top:2rem">
                        <p style="font-size:0.75rem;font-weight:700;text-transform:uppercase;color:var(--text-muted);margin-bottom:0.75rem;letter-spacing:0.05em">Bảo mật</p>
                        <div class="security-card">
                            <div class="security-row">
                                <div class="row-left">
                                    <div class="row-icon">@</div>
                                    <div>
                                        <div class="row-title">Email</div>
                                        <div class="row-sub">${user.email}</div>
                                    </div>
                                </div>
                                <button type="button" class="btn-edit" onclick="openModal('email')">Đổi</button>
                            </div>

                            <div class="security-row">
                                <div class="row-left">
                                    <div class="row-icon">***</div>
                                    <div>
                                        <div class="row-title">Mật khẩu</div>
                                        <div class="row-sub">Thay đổi định kỳ để bảo mật</div>
                                    </div>
                                </div>
                                <button type="button" class="btn-edit" onclick="openModal('password')">Đổi</button>
                            </div>
                        </div>
                    </div>

                    <div id="editFullName" style="display:none;border:1px solid var(--border);border-radius:10px;padding:1.25rem;margin-top:1rem;background:var(--bg-alt)">
                        <form action="/user/profile/update" method="post">
                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                            <input type="hidden" name="email" value="${user.email}">
                            <div class="form-group">
                                <label>Họ và tên mới</label>
                                <input type="text" name="fullName" class="form-control" value="${user.fullName}" required>
                            </div>
                            <div class="form-group">
                                <label>Mật khẩu xác nhận</label>
                                <input type="password" name="currentPassword" class="form-control" required>
                            </div>
                            <div style="display:flex;gap:0.5rem">
                                <button type="submit" class="btn-save" style="flex:1">Lưu</button>
                                <button type="button" class="btn-cancel" style="flex:1" onclick="document.getElementById('editFullName').style.display='none'">Hủy</button>
                            </div>
                        </form>
                    </div>
                </div>

                <div>
                    <h3 style="margin-top:0;margin-bottom:1.5rem;border-bottom:2px solid var(--primary);display:inline-block;padding-bottom:0.25rem;font-size:1.1rem">Hình ảnh</h3>

                    <div style="margin-bottom:2rem">
                        <p style="font-size:0.85rem;font-weight:600;margin-bottom:0.75rem">Ảnh đại diện</p>
                        <div class="tab-buttons">
                            <button type="button" class="tab-btn active" onclick="switchTab('avatar-upload')">Tải lên</button>
                            <button type="button" class="tab-btn" onclick="switchTab('avatar-url')">Link ảnh</button>
                        </div>
                        <div id="avatar-upload" class="tab-content active">
                            <form action="/user/profile/avatar-upload" method="post" enctype="multipart/form-data">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <div class="file-input-wrapper">
                                    <label for="avatarFile" class="file-input-label">Chọn ảnh từ máy</label>
                                    <input type="file" id="avatarFile" name="avatarFile" accept="image/*" onchange="previewImage(this, 'avatarPreview')" style="display:none">
                                </div>
                                <div id="avatarPreview" class="preview-container"></div>
                                <button type="submit" class="btn-save" style="width:100%;margin-top:1rem">Cập nhật</button>
                            </form>
                        </div>
                        <div id="avatar-url" class="tab-content">
                            <form action="/user/profile/avatar" method="post">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <input type="url" name="avatarUrl" class="form-control" placeholder="Dán link ảnh tại đây" onchange="previewImage(this, 'avatarUrlPreview')">
                                <div id="avatarUrlPreview" class="preview-container"></div>
                                <button type="submit" class="btn-save" style="width:100%;margin-top:1rem">Cập nhật</button>
                            </form>
                        </div>
                    </div>

                    <div>
                        <p style="font-size:0.85rem;font-weight:600;margin-bottom:0.75rem">Ảnh nền hồ sơ</p>
                        <div class="tab-buttons">
                            <button type="button" class="tab-btn active" onclick="switchTab('bg-upload')">Tải lên</button>
                            <button type="button" class="tab-btn" onclick="switchTab('bg-url')">Link ảnh</button>
                        </div>
                        <div id="bg-upload" class="tab-content active">
                            <form action="/user/profile/background-upload" method="post" enctype="multipart/form-data">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <div class="file-input-wrapper">
                                    <label for="backgroundFile" class="file-input-label">Chọn ảnh từ máy</label>
                                    <input type="file" id="backgroundFile" name="backgroundFile" accept="image/*" onchange="previewImage(this, 'bgPreview')" style="display:none">
                                </div>
                                <div id="bgPreview" class="preview-container"></div>
                                <button type="submit" class="btn-save" style="width:100%;margin-top:1rem">Cập nhật</button>
                            </form>
                        </div>
                        <div id="bg-url" class="tab-content">
                            <form action="/user/profile/background" method="post">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
                                <input type="url" name="backgroundUrl" class="form-control" placeholder="Dán link ảnh tại đây" onchange="previewImage(this, 'bgUrlPreview')">
                                <div id="bgUrlPreview" class="preview-container"></div>
                                <button type="submit" class="btn-save" style="width:100%;margin-top:1rem">Cập nhật</button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modals -->
<div class="modal-overlay" id="modal-email">
    <div class="modal">
        <div class="modal-head">
            <div>
                <div class="modal-title">Cập nhật Email</div>
                <div class="modal-subtitle">Nhập email mới và mật khẩu hiện tại</div>
            </div>
            <button type="button" class="btn-close" onclick="closeModal('email')">×</button>
        </div>
        <form action="/user/profile/update" method="post" id="emailForm">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <input type="hidden" name="fullName" value="${user.fullName}">
            <div class="modal-body">
                <div class="field">
                    <label>Email mới</label>
                    <input type="email" id="newEmail" name="email" class="form-control" value="${user.email}" required>
                    <span class="field-err" id="emailErr">Email không đúng định dạng</span>
                </div>
                <div class="divider">Xác minh</div>
                <div class="field">
                    <label>Mật khẩu hiện tại</label>
                    <div class="pwd-wrap">
                        <input type="password" id="emailPwd" name="currentPassword" class="form-control" required>
                        <button type="button" class="pwd-toggle" onclick="togglePwd('emailPwd', this)">Hiện</button>
                    </div>
                    <span class="field-err" id="emailPwdErr">Vui lòng nhập mật khẩu</span>
                </div>
            </div>
            <div class="modal-foot">
                <button type="button" class="btn-cancel" onclick="closeModal('email')">Hủy</button>
                <button type="submit" class="btn-save">Cập nhật</button>
            </div>
        </form>
    </div>
</div>

<div class="modal-overlay" id="modal-password">
    <div class="modal">
        <div class="modal-head">
            <div>
                <div class="modal-title">Đổi mật khẩu</div>
                <div class="modal-subtitle">Nhập mật khẩu cũ và mật khẩu mới</div>
            </div>
            <button type="button" class="btn-close" onclick="closeModal('password')">×</button>
        </div>
        <form action="/user/profile/change-password" method="post" id="passwordForm">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <div class="modal-body">
                <div class="field">
                    <label>Mật khẩu cũ</label>
                    <input type="password" id="oldPwd" name="currentPassword" class="form-control" required>
                </div>
                <div class="field">
                    <label>Mật khẩu mới</label>
                    <div class="pwd-wrap">
                        <input type="password" id="newPwd" name="newPassword" class="form-control" required oninput="checkStrength(this.value)">
                    </div>
                    <div class="strength-wrap" id="strengthWrap" style="display:none">
                        <div class="strength-bar-row">
                            <div class="strength-seg" id="s1"></div><div class="strength-seg" id="s2"></div><div class="strength-seg" id="s3"></div><div class="strength-seg" id="s4"></div>
                        </div>
                        <span class="strength-label" id="strengthLabel"></span>
                    </div>
                </div>
                <div class="field">
                    <label>Xác nhận mật khẩu</label>
                    <input type="password" id="confirmPwd" name="confirmPassword" class="form-control" required>
                    <span class="field-err" id="confirmPwdErr">Mật khẩu xác nhận không khớp</span>
                </div>
            </div>
            <div class="modal-foot">
                <button type="button" class="btn-cancel" onclick="closeModal('password')">Hủy</button>
                <button type="submit" class="btn-save">Đổi mật khẩu</button>
            </div>
        </form>
    </div>
</div>

<script>
function openModal(type) { document.getElementById('modal-' + type).classList.add('open'); }
function closeModal(type) { document.getElementById('modal-' + type).classList.remove('open'); }
function switchTab(tabId) {
    const prefix = tabId.split('-')[0];
    document.querySelectorAll('[id^="' + prefix + '"]').forEach(t => t.classList.remove('active'));
    event.target.parentElement.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    document.getElementById(tabId).classList.add('active');
    event.target.classList.add('active');
}
function togglePwd(id, btn) {
    const input = document.getElementById(id);
    input.type = input.type === 'password' ? 'text' : 'password';
    btn.textContent = input.type === 'password' ? 'Hiện' : 'Ẩn';
}
function checkStrength(val) {
    const wrap = document.getElementById('strengthWrap');
    if (!val) { wrap.style.display = 'none'; return; }
    wrap.style.display = 'block';
    let s = 0; if (val.length >= 8) s++; if (/[A-Z]/.test(val)) s++; if (/[0-9]/.test(val)) s++; if (/[^A-Za-z0-9]/.test(val)) s++;
    const cls = ['','filled-weak','filled-ok','filled-good','filled-strong'];
    const lbl = ['','Yếu','Trung bình','Khá','Mạnh'];
    ['s1','s2','s3','s4'].forEach((id, i) => {
        const el = document.getElementById(id); el.className = 'strength-seg';
        if (i < s) el.classList.add(cls[s]);
    });
    document.getElementById('strengthLabel').textContent = lbl[s];
}
function previewImage(input, previewId) {
    const p = document.getElementById(previewId); p.innerHTML = '';
    if (input.type === 'file' && input.files && input.files[0]) {
        const r = new FileReader(); r.onload = e => {
            const img = document.createElement('img'); img.src = e.target.result; img.className = 'image-preview'; p.appendChild(img);
        }; r.readAsDataURL(input.files[0]);
    } else if (input.type === 'url' && input.value) {
        const img = document.createElement('img'); img.src = input.value; img.className = 'image-preview'; p.appendChild(img);
    }
}
</script>
<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
</body>
</html>
