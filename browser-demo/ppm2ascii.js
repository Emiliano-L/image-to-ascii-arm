/*
 * PPM -> ASCII art — JavaScript port of Emiliano Lucas Chavez's ARM assembly
 * (CMPS 2240, myphase4.s; I/O framework by Gordon Griesel).
 *
 * The original reads the file ONE BYTE PER read() SYSCALL and walks it with
 * hand-written parse / read_past_whitespace / read_until_whitespace routines.
 * This port keeps that exact structure, so its output is byte-for-byte what
 * the ARM binary prints (verified against the real binary under qemu-arm).
 */
(function (global) {
  'use strict';

  const PALETTE = ' .:o#@';           // palette: .asciz " .:o#@"

  function run(bytes, fileName = 'image.ppm') {
    let pos = 0, eof = false, out = '';
    const write = (s) => { out += s; };
    // read 1 byte (mov r7,#3 / svc 0). Returns -1 on EOF (r0 == 0).
    const read1 = () => (pos < bytes.length ? bytes[pos++] : -1);
    const isWs = (c) => c === 32 || c === 9 || c === 10 || c === 13;

    // parse: read_past_whitespace then read_until_whitespace into `string`
    function parse() {
      let str = '';
      // read_past_whitespace (rpw) — '#' jumps to read_until_newline2
      for (;;) {
        const c = read1();
        if (c < 0) { eof = true; break; }
        if (c === 35) {                           // '#': skip comment line
          let d;
          while ((d = read1()) >= 0 && d !== 10);
          if (d < 0) { eof = true; return str; }
          continue;                               // b read_past_whitespace
        }
        if (isWs(c)) continue;
        str += String.fromCharCode(c);
        break;
      }
      // read_until_whitespace (ruw)
      for (;;) {
        const c = read1();
        if (c < 0) { eof = true; break; }         // eof1: treat as whitespace
        if (c === 35) {                           // '#' inside token: skip to newline,
          let d;                                  // then resume read_until_whitespace
          while ((d = read1()) >= 0 && d !== 10);
          if (d < 0) { eof = true; break; }
          continue;
        }
        if (isWs(c)) break;                       // whitesp: null-terminate
        str += String.fromCharCode(c);
      }
      return str;
    }
    // atoi.s: decimal digits until a non-digit
    const atoi = (s) => { let n = 0; for (const ch of s) { if (ch < '0' || ch > '9') break; n = n * 10 + (ch.charCodeAt(0) - 48); } return n; };
    const pixelChar = (sum) => PALETTE[(sum >>> 7)] ?? '';  // mov r12, r12, lsr #7 ; ldrb from palette

    write(fileName + '\n');                       // swrite_address r5 ; newline
    if (read1() !== 80) { write(''); return finish('Not a P3 file. Ending.\n'); }   // 'P'
    const magic = read1();
    if (magic !== 51) {                           // not '3'
      if (magic !== 54) return finish('Not a P3 file. Ending.\n\n');
      return p6();
    }

    // ── P3 (ASCII) path ─────────────────────────────────────────────────
    write('Found a P3 image file.\n');
    const [w, h] = header();
    write('Image size in pixels: ' + (w * h));    // (no newline on this path)
    for (let row = 0; row < h; row++) {           // boop
      write('\n');
      for (let col = 0; col < w; col++) {         // booper
        const sum = atoi(parse()) + atoi(parse()) + atoi(parse());
        const ch = pixelChar(sum);
        write(ch + ch);                           // doagain: each pixel printed twice
      }
    }
    return finish('');

    // ── P6 (binary) path ────────────────────────────────────────────────
    function p6() {
      write('Found a P6 image file.\n');
      const [w2, h2] = header();
      write('Image size in pixels: ' + (w2 * h2) + '\n');
      for (let row = 0; row < h2; row++) {        // height_count
        write('\n');
        for (let col = 0; col < w2; col++) {      // printagain: 3 raw bytes per pixel
          let sum = 0;
          for (let k = 0; k < 3; k++) { const b = read1(); sum += b < 0 ? 0 : b; }
          const ch = pixelChar(sum);
          write(ch + ch);
        }
      }
      return finish('');
    }

    function header() {
      write('Width: '); const ws = parse(); write(ws + '\n');
      write('Height: '); const hs = parse(); write(hs + '\n');
      write('Max color value: '); const ms = parse(); write(ms + '\n');
      return [atoi(ws), atoi(hs)];
    }
    function finish(msg) { return { text: out + msg, eof }; }
  }

  // Encode RGBA pixels (from a canvas) as a PPM file, P3 or P6
  function encodePPM(rgba, w, h, kind = 'P3') {
    if (kind === 'P6') {
      const head = new TextEncoder().encode(`P6\n# made in the browser\n${w} ${h}\n255\n`);
      const body = new Uint8Array(w * h * 3);
      for (let i = 0, j = 0; i < rgba.length; i += 4) { body[j++] = rgba[i]; body[j++] = rgba[i + 1]; body[j++] = rgba[i + 2]; }
      const all = new Uint8Array(head.length + body.length);
      all.set(head); all.set(body, head.length);
      return all;
    }
    let s = `P3\n# made in the browser\n${w} ${h}\n255\n`;
    for (let y = 0; y < h; y++) {
      const row = [];
      for (let x = 0; x < w; x++) { const i = (y * w + x) * 4; row.push(rgba[i], rgba[i + 1], rgba[i + 2]); }
      s += row.join(' ') + '\n';
    }
    return new TextEncoder().encode(s);
  }

  const api = { run, encodePPM, PALETTE };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else global.PPM2ASCII = api;
})(this);
