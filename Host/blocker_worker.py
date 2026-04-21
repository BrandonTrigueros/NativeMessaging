import database
import os
import datetime

HOSTS_PATH = r"C:\Windows\System32\drivers\etc\hosts"
LOG_PATH = r"C:\TestNativeMessaging\Host\worker.log"

def log(msg):
    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    with open(LOG_PATH, "a") as f:
        f.write(f"{timestamp} - {msg}\n")

def process_queue():
    pending = database.get_pending()
    if not pending:
        return

    log(f"Procesando {len(pending)} dominios nuevos...")
    
    try:
        with open(HOSTS_PATH, 'r') as f:
            current_content = f.read()

        new_entries = []
        for domain in pending:
            if f" {domain}" not in current_content:
                new_entries.append(f"0.0.0.0 {domain}")
                log(f"Bloqueando: {domain}")
            else:
                log(f"Saltado (Ya existe): {domain}")
        
        if new_entries:
            # Quitamos atributos, escribimos, ponemos atributos
            os.system(f'attrib -r -s "{HOSTS_PATH}"')
            
            with open(HOSTS_PATH, 'a') as f:
                f.write("\n" + "\n".join(new_entries))
                
            os.system(f'attrib +r +s "{HOSTS_PATH}"')
            os.system('ipconfig /flushdns')
            
            # Solo marcamos como procesados si la escritura fue exitosa
            database.mark_processed(pending)
            log("Escritura en HOSTS exitosa.")
        else:
            # Si todos ya existían, los marcamos como procesados para no reintentar
            database.mark_processed(pending)
            log("Todos los dominios ya existian.")

    except Exception as e:
        log(f"ERROR CRITICO: {str(e)}")

if __name__ == "__main__":
    process_queue()