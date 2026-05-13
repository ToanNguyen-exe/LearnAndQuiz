module.exports = {
    content: ["./src/main/resources/templates/**/*.{html,js}"],
    plugins: [require("daisyui")],
}

function startTimer(duration, display, form) {
    let remaining = duration;

    const interval = setInterval(function () {
        const minutes = Math.floor(remaining / 60);
        const seconds = remaining % 60;

        display.textContent = 
            (minutes < 10 ? "0" + minutes : minutes) + ":" + 
            (seconds < 10 ? "0" + seconds : seconds);

        // Warning color at 5 minutes
        if (remaining <= 300) {
            display.parentElement.style.background = '#f59e0b';
        }
        // Urgent color at 1 minute
        if (remaining <= 60) {
            display.parentElement.style.background = '#ef4444';
        }

        if (--remaining < 0) {
            clearInterval(interval);
            alert('Hết thời gian! Bài thi của bạn sẽ được tự động nộp.');
            // Add hidden field to indicate timeout
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'timeout';
            input.value = 'true';
            form.appendChild(input);
            form.submit();
        }
    }, 1000);
}

// Highlight selected option
document.addEventListener('DOMContentLoaded', function () {
    const options = document.querySelectorAll('.option-label input[type="radio"], .option-label input[type="checkbox"]');
    options.forEach(function (input) {
        input.addEventListener('change', function () {
            if (this.type === 'radio') {
                const name = this.name;
                document.querySelectorAll(`input[name="${name}"]`).forEach(function (r) {
                    r.closest('.option-label').classList.remove('selected');
                });
            }
            this.closest('.option-label').classList.toggle('selected', this.checked);
        });
    });
});
