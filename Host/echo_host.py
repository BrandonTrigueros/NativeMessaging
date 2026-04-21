import sys
import json
import struct
import os

# Asegurar que podemos importar database.py
sys.path.append(os.path.dirname(os.path.abspath(__file__)))
import database

# Log file para debug
LOG_FILE = os.path.join(os.path.dirname(__file__), 'native_host.log')

def log(message):
    with open(LOG_FILE, 'a', encoding='utf-8') as f:
        f.write(f"{message}\n")

# El protocolo requiere leer la longitud del mensaje primero (4 bytes)
def get_message():
    raw_length = sys.stdin.buffer.read(4)
    if len(raw_length) == 0:
        log("Sin más datos, cerrando...")
        sys.exit(0)
    if len(raw_length) < 4:
        log(f"Datos incompletos: {len(raw_length)} bytes")
        sys.exit(1)
    message_length = struct.unpack('@I', raw_length)[0]
    if message_length > 1024*1024:  # Max 1MB según documentación
        log(f"Mensaje muy grande: {message_length} bytes")
        sys.exit(1)
    message = sys.stdin.buffer.read(message_length).decode('utf-8')
    return json.loads(message)

# El protocolo requiere enviar la longitud del mensaje primero (4 bytes)
def send_message(message_content):
    encoded_content = json.dumps(message_content).encode('utf-8')
    encoded_length = struct.pack('@I', len(encoded_content))
    sys.stdout.buffer.write(encoded_length)
    sys.stdout.buffer.write(encoded_content)
    sys.stdout.buffer.flush()

if __name__ == '__main__':
    log("=== Hosts Blocker Iniciado ===")
    try:
        while True:
            try:
                log("Esperando mensaje...")
                received = get_message()
                log(f"Mensaje recibido: {received}")
                
                # Manejar acciones
                if received.get('action') == 'addDomain':
                    domain = received.get('domain')
                    success = database.add_domain(domain)
                    response = {"status": "queued" if success else "error", "domain": domain}
                    send_message(response)
                    log(f"Dominio agregado: {domain}")
                elif received.get('action') == 'ping':
                    response = {"status": "pong"}
                    send_message(response)
                    log("Ping respondido")
                else:
                    # Echo por defecto
                    response = {"echo": received}
                    send_message(response)
                    
                log(f"Respuesta enviada: {response}")
            except (KeyboardInterrupt, SystemExit):
                log("Cerrando host...")
                break
            except Exception as e:
                log(f"Error: {e}")
                break
    finally:
        log("=== Hosts Blocker Finalizado ===")