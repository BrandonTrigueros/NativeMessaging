import sqlite3
import os

# Base de datos en la misma carpeta que este script
DB_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'blocklist.db')

def init_db():
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute('''CREATE TABLE IF NOT EXISTS queue
                 (id INTEGER PRIMARY KEY AUTOINCREMENT, 
                  domain TEXT UNIQUE, 
                  processed INTEGER DEFAULT 0,
                  timestamp DATETIME DEFAULT CURRENT_TIMESTAMP)''')
    conn.commit()
    conn.close()

def add_domain(domain):
    try:
        conn = sqlite3.connect(DB_PATH)
        c = conn.cursor()
        c.execute("INSERT OR IGNORE INTO queue (domain) VALUES (?)", (domain,))
        conn.commit()
        conn.close()
        return True
    except:
        return False

def get_pending():
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    c.execute("SELECT domain FROM queue WHERE processed = 0")
    rows = c.fetchall()
    conn.close()
    return [r[0] for r in rows]

def mark_processed(domains):
    conn = sqlite3.connect(DB_PATH)
    c = conn.cursor()
    for d in domains:
        c.execute("UPDATE queue SET processed = 1 WHERE domain = ?", (d,))
    conn.commit()
    conn.close()

init_db()
