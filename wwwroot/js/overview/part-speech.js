// ══════════════════════════════════════════════════════════════════════════════
// part-speech.js — Text-to-Speech (TTS) and Speech-to-Text (STT) utilities
// ══════════════════════════════════════════════════════════════════════════════

// Shared state (consumed by part-helpers.js backToList as well)
let activeRecognizer = null;

// ── Text-to-Speech ────────────────────────────────────────────────────────────
function speak(text, lang) {
    if (!text || !('speechSynthesis' in window)) return;
    const utt = new SpeechSynthesisUtterance(text);
    utt.lang  = lang || 'ja-JP';
    utt.rate  = 0.8;
    speechSynthesis.cancel();
    speechSynthesis.speak(utt);
}

// ── Speech Recognition ────────────────────────────────────────────────────────
function toggleRecord(btnId, statusId, questionText, resultId, isPassage) {
    const btn    = document.getElementById(btnId);
    const status = document.getElementById(statusId);
    if (!btn || !status) return;

    // Stop if already recording
    if (btn.classList.contains('recording')) {
        if (activeRecognizer) activeRecognizer.stop();
        return;
    }

    if (!('SpeechRecognition' in window || 'webkitSpeechRecognition' in window)) {
        showToast('Trình duyệt không hỗ trợ ghi âm. Hãy dùng Chrome.', 'error');
        return;
    }

    const SR  = window.SpeechRecognition || window.webkitSpeechRecognition;
    const rec = new SR();
    rec.lang            = 'ja-JP';
    rec.continuous      = false;
    rec.interimResults  = false;
    activeRecognizer    = rec;

    btn.classList.add('recording');
    status.textContent = '🎤 Đang nghe...';

    rec.onresult = (e) => {
        const transcript = e.results[0][0].transcript;
        btn.classList.remove('recording');
        status.textContent = 'Đã ghi âm xong';
        showRecordResult(resultId, transcript, questionText, isPassage);
    };

    rec.onerror = (e) => {
        btn.classList.remove('recording');
        status.textContent = 'Lỗi ghi âm: ' + e.error;
    };

    rec.onend = () => {
        btn.classList.remove('recording');
        activeRecognizer = null;
    };

    rec.start();
}

// ── Display recording result ──────────────────────────────────────────────────
function showRecordResult(resultId, transcript, questionText, isPassage) {
    const el = document.getElementById(resultId);
    if (!el) return;
    el.style.display = 'block';
    el.innerHTML = `
        <div style="background:#f0f9ff;border:1.5px solid rgba(14,165,233,0.3);border-radius:12px;padding:12px 14px">
            <p style="color:#0891b2;font-size:11px;font-weight:800;margin:0 0 6px;text-transform:uppercase;letter-spacing:0.08em">🗣️ Bạn nói:</p>
            <p style="color:#111827;font-size:14px;font-weight:600;margin:0;line-height:1.6">"${transcript}"</p>
            ${isPassage ? `<p style="color:#9ca3af;font-size:12px;margin:6px 0 0">Hãy so sánh với đoạn văn mẫu bên trên.</p>` : ''}
            <button onclick="this.parentElement.parentElement.style.display='none'"
                    style="margin-top:8px;font-size:12px;color:#9ca3af;border:1.5px solid #e5e7eb;
                           background:none;cursor:pointer;padding:4px 10px;border-radius:8px;
                           transition:all 0.15s"
                    onmouseover="this.style.color='#374151';this.style.borderColor='#9ca3af'"
                    onmouseout="this.style.color='#9ca3af';this.style.borderColor='#e5e7eb'">
                Xóa
            </button>
        </div>`;

}
