"""
Server tiruan MockAPI untuk latihan Modul 12 (hanya pakai library bawaan Python).

Jalankan:   python3 tool/mock_server.py
Endpoint:   http://localhost:3000/modul12        (GET list, POST)
            http://localhost:3000/modul12/<id>   (GET, PUT, DELETE)

Perilakunya meniru mockapi.io:
  GET    -> 200 + JSON
  POST   -> 201 + data baru (id dibuat server)
  PUT    -> 200 + data yang sudah diubah
  DELETE -> 200 + data yang dihapus
  id tidak ada -> 404 "Not found"
Data hanya disimpan di memori: hilang kalau server dimatikan.
"""

import json
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST, PORT, RESOURCE = "127.0.0.1", 3000, "modul12"

items = [
    {"id": "1", "createdAt": "2026-12-01T00:00:00.000Z",
     "title": "Belajar HTTP", "description": "GET, POST, PUT, DELETE"},
    {"id": "2", "createdAt": "2026-12-01T00:00:00.000Z",
     "title": "Belajar JSON", "description": "jsonEncode & jsonDecode"},
]
next_id = 3


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, payload):
        body = (payload if isinstance(payload, str) else json.dumps(payload)).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json" if not isinstance(payload, str) else "text/plain")
        self.send_header("Content-Length", str(len(body)))
        # CORS: dibutuhkan kalau app dijalankan di Chrome (flutter run -d chrome)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()
        self.wfile.write(body)

    def _route(self):
        parts = [p for p in self.path.split("?")[0].split("/") if p]
        if not parts or parts[0] != RESOURCE or len(parts) > 2:
            return None, None
        return True, (parts[1] if len(parts) == 2 else None)

    def _find(self, item_id):
        return next((i for i in items if i["id"] == item_id), None)

    def _body(self):
        length = int(self.headers.get("Content-Length") or 0)
        try:
            data = json.loads(self.rfile.read(length) or b"{}")
        except json.JSONDecodeError:
            return None
        return data if isinstance(data, dict) else None

    def do_OPTIONS(self):
        self._send(204, "")

    def do_GET(self):
        ok, item_id = self._route()
        if not ok:
            return self._send(404, "Not found")
        if item_id is None:
            return self._send(200, items)
        item = self._find(item_id)
        self._send(200, item) if item else self._send(404, "Not found")

    def do_POST(self):
        global next_id
        ok, item_id = self._route()
        if not ok or item_id is not None:
            return self._send(404, "Not found")
        data = self._body()
        if data is None:
            return self._send(400, "Bad JSON")
        data.pop("id", None)
        item = {"id": str(next_id),
                "createdAt": datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z"),
                **data}
        next_id += 1
        items.append(item)
        self._send(201, item)

    def do_PUT(self):
        ok, item_id = self._route()
        item = self._find(item_id) if ok and item_id else None
        if not item:
            return self._send(404, "Not found")
        data = self._body()
        if data is None:
            return self._send(400, "Bad JSON")
        data.pop("id", None)
        item.update(data)
        self._send(200, item)

    def do_DELETE(self):
        ok, item_id = self._route()
        item = self._find(item_id) if ok and item_id else None
        if not item:
            return self._send(404, "Not found")
        items.remove(item)
        self._send(200, item)


if __name__ == "__main__":
    print(f"Mock API jalan di http://localhost:{PORT}/{RESOURCE}  (Ctrl+C untuk berhenti)")
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
