"""Envoie un fichier .tft a l'ecran TJC par la liaison serie (d'apres tjc_upload.py de SanderEthx, GPL-3.0)."""
import sys, time, serial
END = b"\xff\xff\xff"

def connexion(s):
    for _ in range(3):
        for baud in (115200, 9600, 57600, 921600):
            s.baudrate = baud
            s.reset_input_buffer()
            s.write(END + b"connect" + END)
            time.sleep(0.6)
            d = s.read(256)
            if b"comok" in d:
                return d[d.index(b"comok"):].split(END)[0].decode(errors="replace")
    sys.exit('FAILED: the screen does not answer (nothing was sent).')

def confirme(s, delai):
    t = time.time()
    while time.time() - t < delai:
        if s.read(1) == b"\x05":
            return True
    return False

data = open(sys.argv[1], "rb").read()
with serial.Serial(sys.argv[2], 115200, timeout=0.2) as s:
    info = connexion(s)
    print('Screen:', info, flush=True)
    if "TJC4827X243" not in info:
        sys.exit('FAILED: unexpected screen model (nothing was sent).')
    s.reset_input_buffer()
    s.write("whmi-wri {},115200,0".format(len(data)).encode() + END)
    s.flush()
    time.sleep(0.05)
    s.baudrate = 115200
    if not confirme(s, 15):
        sys.exit('FAILED: the screen refused the upload.')
    n, dernier = 0, -5
    while n < len(data):
        s.write(data[n:n + 4096])
        if not confirme(s, 15):
            sys.exit('FAILED: upload stopped at {} bytes.'.format(n))
        n += 4096
        p = min(100, n * 100 // len(data))
        if p >= dernier + 5:
            dernier = p
            print("  {} %".format(p), flush=True)
print('Upload finished, the screen restarts.', flush=True)
