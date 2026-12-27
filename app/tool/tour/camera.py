"""Takes the pictures the tour asks for. Use: camera.py android|ios <device> <folder>. Ends when the tour ends."""
import http.server
import pathlib
import subprocess
import sys
import urllib.parse

kind, device, out = sys.argv[1], sys.argv[2], pathlib.Path(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
log = open(out / 'log.txt', 'a', encoding='utf-8')


class Camera(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        what, _, rest = self.path[1:].partition('/')
        rest = urllib.parse.unquote(rest)
        if what == 'shot':
            f = out / f'{rest}.png'
            if kind == 'android':
                f.write_bytes(subprocess.run(['adb', '-s', device, 'exec-out', 'screencap', '-p'], capture_output=True, timeout=60).stdout)
            else:
                subprocess.run(['xcrun', 'simctl', 'io', device, 'screenshot', str(f)], timeout=60)
            rest = f'picture {rest}'
        log.write(f'{what} {rest}\n')
        log.flush()
        print(what, rest, flush=True)
        self.send_response(200)
        self.send_header('Content-Length', '0')
        self.end_headers()
        if what == 'done':
            self.server.over = True

    def log_message(self, *a):
        pass


s = http.server.HTTPServer(('0.0.0.0', 9009), Camera)
s.over = False
while not s.over:
    s.handle_request()
