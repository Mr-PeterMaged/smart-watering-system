"""A tiny local cloud with the same web calls as ThingSpeak, so the whole system runs without an account.

  python cloud_server.py [port]        then open http://127.0.0.1:8219
  POST /update                         field1..field8, created_at, api_key
  POST /channels/1/bulk_update.json     JSON with write_api_key and a list of updates
  GET  /channels/1/feeds.json?results=N
Only programs on this computer can reach it."""
import html, json, sys, threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

KEY = 'LOCAL-DEMO-KEY'                 # not a secret: a placeholder for this local demo
NAMES = ['Soil moisture', 'Water missing (mm)', 'Evaporation (mm/h)', 'Rain (mm/h)', 'Irrigation (mm/h)', 'Rain forecast (mm)']
FEED = []
LOCK = threading.Lock()


def chart(k):
    y = [float(e['field%d' % (k+1)] or 0) for e in FEED[-1500:]] or [0]
    lo, hi = min(y), max(y); s = (hi-lo) or 1
    p = ' '.join('%.1f,%.1f' % (560*i/max(1, len(y)-1), 110-100*(v-lo)/s) for i, v in enumerate(y))
    return f'<section><h2>{html.escape(NAMES[k])}: {y[-1]:.3g}</h2><svg viewBox="0 0 560 115"><polyline points="{p}"/></svg><p>{lo:.3g} to {hi:.3g}</p></section>'


class Cloud(BaseHTTPRequestHandler):
    def send(self, body, kind='application/json', code=200):
        b = body.encode(); self.send_response(code); self.send_header('Content-Type', kind + '; charset=utf-8'); self.send_header('Content-Length', str(len(b))); self.end_headers(); self.wfile.write(b)

    def do_POST(self):
        raw = self.rfile.read(min(int(self.headers.get('Content-Length', 0)), 500000)).decode(); path = urlparse(self.path).path
        try:
            if path == '/channels/1/bulk_update.json': d = json.loads(raw); key, rows = d['write_api_key'], d['updates']; rows = rows if isinstance(rows, list) else [rows]
            elif path == '/update': d = {k: v[0] for k, v in parse_qs(raw).items()}; key, rows = d.get('api_key'), [d]
            else: return self.send('0', 'text/plain', 404)
            if key != KEY: return self.send('0', 'text/plain', 401)
            new = [dict({'field%d' % i: ('%.6g' % float(r['field%d' % i]) if 'field%d' % i in r else None) for i in range(1, 9)}, created_at=str(r.get('created_at', ''))[:30]) for r in rows]
        except (ValueError, KeyError, TypeError, AttributeError): return self.send('0', 'text/plain', 400)
        with LOCK:
            for e in new: e['entry_id'] = len(FEED)+1; FEED.append(e)
        self.send(json.dumps({'success': True}) if path != '/update' else str(len(FEED)), 'application/json' if path != '/update' else 'text/plain')

    def do_GET(self):
        u = urlparse(self.path)
        if u.path == '/channels/1/feeds.json':
            n = parse_qs(u.query).get('results', ['100'])[0]; return self.send(json.dumps({'channel': {'id': 1, 'name': 'Smart watering'}, 'feeds': FEED[-int(n if n.isdigit() else 100):]}))
        if u.path != '/': return self.send('{}', code=404)
        self.send('<!doctype html><meta charset=utf-8><meta http-equiv=refresh content=5><title>Smart watering</title><style>body{font:15px system-ui;margin:24px;background:#f5f6f3;color:#223}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(330px,1fr));gap:16px}section{background:#fff;border:1px solid #dde;border-radius:8px;padding:12px}h2{font-size:16px;margin:0 0 8px}p{margin:4px 0 0;color:#667}polyline{fill:none;stroke:#1d7a5f;stroke-width:1.6}</style>'
                  f'<h1>Smart watering</h1><p>{len(FEED)} messages. Last: {html.escape(FEED[-1]["created_at"]) if FEED else "none"}</p><main>' + ''.join(chart(k) for k in range(6)) + '</main>', 'text/html')

    def log_message(self, *a): pass


if __name__ == '__main__': ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1]) if len(sys.argv) > 1 else 8219), Cloud).serve_forever()
