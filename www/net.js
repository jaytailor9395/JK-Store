/* Room messaging. Connects to more than one free public MQTT server at once and
   sends on all of them, so one server being down does not break a room. */
(function (root) {
  'use strict';
  const DEFAULT = ['wss://broker.emqx.io:8084/mqtt', 'wss://broker.hivemq.com:8884/mqtt'];
  const q = new URLSearchParams(location.search).get('b');
  const URLS = q ? q.split(',') : DEFAULT;

  class Net {
    constructor(code, role, pid, onMsg, onStatus) {
      this.pid = pid; this.n = 0; this.seen = new Set(); this.up = new Set(); this.closed = false;
      this.tag = Math.random().toString(36).slice(2, 7);
      const base = 'jkludo/v1/' + code;
      this.out = base + (role === 'host' ? '/h' : '/c');
      const inn = base + (role === 'host' ? '/c' : '/h');
      this.clients = URLS.map((u, k) => {
        const c = root.mqtt.connect(u, {
          clientId: 'jkl_' + pid + '_' + this.tag + k, clean: true, keepalive: 20,
          reconnectPeriod: 2000, connectTimeout: 8000, queueQoSZero: false
        });
        c.on('connect', () => c.subscribe(inn, { qos: 0 }, err => {
          if (this.closed || err) return;
          this.up.add(k); onStatus(this.up.size);
        }));
        c.on('close', () => { if (this.up.delete(k) && !this.closed) onStatus(this.up.size); });
        c.on('error', () => {});
        c.on('message', (tp, buf) => {
          if (this.closed || buf.length > 8000) return;
          let m; try { m = JSON.parse(buf.toString()); } catch (e) { return; }
          if (!m || typeof m !== 'object' || typeof m.id !== 'string' || this.seen.has(m.id)) return;
          this.seen.add(m.id);
          if (this.seen.size > 600) this.seen = new Set([...this.seen].slice(-300));
          onMsg(m);
        });
        return c;
      });
    }
    send(o) {
      const s = JSON.stringify(Object.assign({ id: this.pid + this.tag + (this.n++), f: this.pid }, o));
      this.clients.forEach(c => { if (c.connected) c.publish(this.out, s, { qos: 0 }); });
    }
    close() { this.closed = true; setTimeout(() => this.clients.forEach(c => c.end(true)), 250); }
  }
  root.Net = Net;
})(window);
