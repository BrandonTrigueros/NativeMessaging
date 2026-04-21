const domainDiv = document.getElementById('domain');
const blockBtn = document.getElementById('blockBtn');
const statusDiv = document.getElementById('status');

// Obtener URL actual limpia
chrome.tabs.query({active: true, currentWindow: true}, function(tabs) {
    if (tabs[0] && tabs[0].url) {
        try {
            const url = new URL(tabs[0].url);
            if (['http:', 'https:'].includes(url.protocol)) {
                domainDiv.textContent = url.hostname;
                blockBtn.onclick = () => addToQueue(url.hostname);
            } else {
                domainDiv.textContent = "Página de sistema";
                blockBtn.disabled = true;
            }
        } catch (e) {
            domainDiv.textContent = "Error URL";
            blockBtn.disabled = true;
        }
    }
});

function showStatus(msg, type) {
    statusDiv.textContent = msg;
    statusDiv.style.display = 'block';
    if (type === 'success') {
        statusDiv.style.backgroundColor = '#d4edda';
        statusDiv.style.color = '#155724';
    } else {
        statusDiv.style.backgroundColor = '#f8d7da';
        statusDiv.style.color = '#721c24';
    }
}

// Enviar al background (que hablará con Python)
function addToQueue(domain) {
    blockBtn.disabled = true;
    blockBtn.textContent = "Procesando...";
    
    chrome.runtime.sendMessage({
        action: 'addDomain',
        domain: domain
    }, (response) => {
        if (chrome.runtime.lastError) {
             showStatus("Error: " + chrome.runtime.lastError.message, 'error');
             blockBtn.textContent = "Error";
             return;
        }

        if (response && response.success) {
            showStatus("✅ ¡Enviado a la base de datos! El bloqueo ocurrirá en 1 min.", 'success');
            blockBtn.textContent = "Enviado";
        } else {
            const err = response ? response.error : "Error desconocido";
            showStatus("❌ " + err, 'error');
            blockBtn.disabled = false;
            blockBtn.textContent = "Reintentar";
        }
    });
}
