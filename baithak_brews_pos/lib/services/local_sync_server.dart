import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../state/cafe_store.dart';

/// Built-in local Wi-Fi HTTP server (`dart:io`) so staff phones on the same
/// cafe Wi-Fi can view tables and punch live orders directly onto this PC
/// without any external server, Firebase, or Supabase.
class LocalSyncServer {
  final CafeStore store;
  HttpServer? _server;
  String? activeUrl;

  LocalSyncServer(this.store);

  bool get isRunning => _server != null;

  Future<String?> start({int port = 8080}) async {
    if (kIsWeb) return null;
    if (_server != null) return activeUrl;

    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
      final ip = await _detectLocalIp();
      activeUrl = 'http://${ip ?? 'localhost'}:$port';

      _server!.listen((HttpRequest req) async {
        try {
          await _handleRequest(req);
        } catch (_) {
          req.response.statusCode = HttpStatus.internalServerError;
          await req.response.close();
        }
      });
      return activeUrl;
    } catch (_) {
      _server = null;
      activeUrl = null;
      return null;
    }
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    activeUrl = null;
  }

  Future<String?> _detectLocalIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback &&
              (addr.address.startsWith('192.168.') ||
                  addr.address.startsWith('10.') ||
                  addr.address.startsWith('172.'))) {
            return addr.address;
          }
        }
      }
      if (interfaces.isNotEmpty && interfaces.first.addresses.isNotEmpty) {
        return interfaces.first.addresses.first.address;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _handleRequest(HttpRequest req) async {
    final res = req.response;
    res.headers.set('Access-Control-Allow-Origin', '*');

    if (req.method == 'GET' && req.uri.path == '/') {
      res.headers.contentType = ContentType.html;
      res.write(_mobileStaffHtml());
      await res.close();
      return;
    }

    if (req.method == 'GET' && req.uri.path == '/api/state') {
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode({
        'tables': store.tables
            .map((t) => {
                  'id': t.id,
                  'name': t.name,
                  'customerCount': t.customerCount,
                  'total': t.currentTotal,
                  'items': t.items
                      .map((i) => {
                            'id': i.menuItem.id,
                            'name': i.menuItem.name,
                            'qty': i.quantity,
                            'note': i.note,
                            'total': i.totalSelling,
                          })
                      .toList(),
                })
            .toList(),
        'menu': store.menuItems
            .where((m) => m.isAvailable)
            .map((m) => {
                  'id': m.id,
                  'name': m.name,
                  'category': m.category,
                  'price': m.sellingPrice,
                  'jain': m.isJainAvailable,
                })
            .toList(),
      }));
      await res.close();
      return;
    }

    if (req.method == 'POST' && req.uri.path == '/api/add') {
      final body = await utf8.decoder.bind(req).join();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final tableId = (data['tableId'] ?? '').toString();
      final itemId = (data['itemId'] ?? '').toString();
      final note = (data['note'] ?? '').toString();

      final menuIdx = store.menuItems.indexWhere((m) => m.id == itemId);
      final tableExists = store.tables.any((t) => t.id == tableId);
      if (menuIdx >= 0 && tableExists) {
        store.addItemToTable(tableId, store.menuItems[menuIdx]);
        if (note.isNotEmpty) {
          store.updateItemNote(tableId, itemId, note);
        }
        res.headers.contentType = ContentType.json;
        res.write(jsonEncode({'ok': true}));
      } else {
        res.statusCode = HttpStatus.badRequest;
        res.write(jsonEncode({'ok': false}));
      }
      await res.close();
      return;
    }

    res.statusCode = HttpStatus.notFound;
    res.write('Not found');
    await res.close();
  }

  String _mobileStaffHtml() => r'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width,initial-scale=1"/>
<title>Baithak & Brews — Staff Waiter Pad</title>
<style>
body{margin:0;font-family:sans-serif;background:#FAF6F0;color:#3B2314;padding-bottom:70px}
header{background:#3B2314;color:#F6EFE6;padding:14px 16px;font-weight:bold;display:flex;justify-content:space-between;align-items:center}
.wrap{padding:12px;max-width:720px;margin:0 auto}
.tabs{display:flex;gap:8px;overflow-x:auto;padding-bottom:8px}
.tab{padding:8px 12px;border-radius:10px;border:1px solid #D8C5B4;background:#fff;white-space:nowrap;font-weight:700;cursor:pointer}
.tab.active{background:#3B2314;color:#fff}
.tab.busy{border-color:#C65D3B;color:#C65D3B}
.tab.active.busy{color:#D99B26}
.card{background:#fff;border:1px solid #E5D7C8;border-radius:12px;padding:12px;margin:10px 0}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:8px}
.item{background:#fff;border:1px solid #E5D7C8;border-radius:10px;padding:10px;cursor:pointer}
.price{color:#C65D3B;font-weight:800;margin-top:4px}
select,input{padding:8px;border-radius:8px;border:1px solid #D8C5B4;width:100%;box-sizing:border-box;margin-bottom:8px}
</style>
</head>
<body>
<header>
  <span>Baithak &amp; Brews • Live Wi-Fi Order</span>
  <button onclick="loadState()" style="background:#C65D3B;color:#fff;border:none;padding:6px 10px;border-radius:6px">Refresh</button>
</header>
<div class="wrap">
  <div class="tabs" id="tables"></div>
  <div class="card" id="billBox">Loading...</div>
  <input id="noteInput" placeholder="Optional Note before tapping item (e.g. Jain, Less Sugar)"/>
  <div class="grid" id="menuGrid"></div>
</div>
<script>
let state = {tables:[], menu:[]};
let selTable = 't1';
async function loadState(){
  const r = await fetch('/api/state');
  state = await r.json();
  render();
}
function render(){
  const tDiv = document.getElementById('tables');
  tDiv.innerHTML = '';
  state.tables.forEach(t => {
    const b = document.createElement('button');
    b.className = 'tab' + (t.id===selTable?' active':'') + (t.items.length?' busy':'');
    b.textContent = `${t.name}${t.total>0?' (₹'+Math.round(t.total)+')':''}`;
    b.onclick = () => { selTable = t.id; render(); };
    tDiv.appendChild(b);
  });
  const cur = state.tables.find(t=>t.id===selTable) || state.tables[0];
  const box = document.getElementById('billBox');
  if(cur){
    box.innerHTML = `<b>${cur.name} (${cur.customerCount}P) — ₹${Math.round(cur.total)}</b><br/>` +
      (cur.items.length ? cur.items.map(i=>`• ${i.name} ×${i.qty} ${i.note?'['+i.note+']':''} = ₹${Math.round(i.total)}`).join('<br/>') : '<span style="color:gray">No items yet</span>');
  }
  const mDiv = document.getElementById('menuGrid');
  mDiv.innerHTML = '';
  state.menu.forEach(m => {
    const d = document.createElement('div');
    d.className = 'item';
    d.innerHTML = `<b>${m.name}</b><div class="price">₹${Math.round(m.price)}</div>`;
    d.onclick = () => addItem(m.id);
    mDiv.appendChild(d);
  });
}
async function addItem(itemId){
  const note = document.getElementById('noteInput').value.trim();
  await fetch('/api/add', {method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify({tableId:selTable, itemId, note})});
  document.getElementById('noteInput').value = '';
  await loadState();
}
loadState();
setInterval(loadState, 4000);
</script>
</body>
</html>''';
}

