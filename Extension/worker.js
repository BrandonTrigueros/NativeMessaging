console.log("Hosts Blocker Worker iniciado");

chrome.runtime.onMessage.addListener((request, sender, sendResponse) => {
  if (request.action === 'addDomain') {
    // Conexión nativa directa
    try {
        const port = chrome.runtime.connectNative('com.test.echo');
        
        port.onMessage.addListener((response) => {
            console.log("Respuesta Python:", response);
            sendResponse({ success: true, response: response });
            port.disconnect();
        });

        port.onDisconnect.addListener(() => {
            const error = chrome.runtime.lastError;
            console.error("Desconexión:", error);
            sendResponse({ 
                success: false, 
                error: error ? error.message : "Error desconocido de Native Host" 
            });
        });

        port.postMessage({ action: 'addDomain', domain: request.domain });
        
    } catch (e) {
        sendResponse({ success: false, error: e.message });
    }
    return true; // Keep channel open
  }
});