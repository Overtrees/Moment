#!/usr/bin/env python3
# census 集合恒等普查引擎（infra 批 2026-12-08 自
# verify_ios.d/01 段内嵌 heredoc 抽出单源）：判据与原
# 内嵌版逐字等价（BRE/ERE/定串/计数/出现数口径不变），
# 增常驻 serve 模式——文件行缓存（mtime+size 失效）与
# 正则编译缓存跨调用复用，@e/@t 内容直传免临时文件。
# 一次性模式：verify_ios_census.py <census 参数…>，
# 失败行打 stdout、rc 1（同旧 heredoc）。
# serve 协议（stdin/stdout 二进制）：请求 = 参数个数行
# + 每参「字节长行 + 原始字节」；响应 = rc 行 + 失败
# 行数行 + 失败行原文（quiet 时行数为 0）。
import re, sys
CLS = {'alpha': 'A-Za-z', 'digit': '0-9', 'alnum': 'A-Za-z0-9',
       'space': r'\s', 'upper': 'A-Z', 'lower': 'a-z',
       'xdigit': 'A-Fa-f0-9', 'blank': r' \t',
       'punct': r'!-/:-@\[-`{-~', 'cntrl': r'\x00-\x1f\x7f',
       'print': r'\x20-\x7e', 'graph': r'\x21-\x7e'}
def _cls(p):
    for k, v in CLS.items():
        p = p.replace('[:%s:]' % k, v)
    return p
def _xlate(p, ere):
    p = _cls(p); out = []; i = 0; n = len(p); incls = False; atom = False
    while i < n:
        c = p[i]
        if incls:
            out.append(c)
            if c == ']' and out[-2] not in ('[', '^'):
                incls = False
            i += 1; continue
        if c == '[':
            incls = True; out.append(c); i += 1; atom = True; continue
        if c == '\\' and i + 1 < n:
            d = p[i + 1]
            if not ere and d in '()+?|':
                out.append(d); atom = True
            elif not ere and d == '{':
                j = p.find('\\}', i + 2)
                if j > 0:
                    out.append('{' + p[i + 2:j] + '}'); i = j + 2
                    atom = True; continue
                out.append(re.escape('{')); atom = True
            elif d in '<>':
                out.append(r'\b'); atom = False
            elif d in 'bBwWsS':
                out.append('\\' + d); atom = False
            elif d.isdigit() and d != '0':
                out.append('\\' + d); atom = True
            else:
                out.append(re.escape(d)); atom = True
            i += 2; continue
        if not ere and c in '()+?|{}':
            out.append(re.escape(c)); atom = True
        elif c == '*' and not ere and not atom:
            out.append(r'\*'); atom = True
        elif c == '^':
            anchor = (i == 0 or p[i - 2:i] in ('\\(', '\\|')
                      or (ere and p[i - 1] in '(|'))
            out.append('^' if anchor else r'\^'); atom = False
        elif c == '$':
            anchor = (i == n - 1 or p[i + 1:i + 3] in ('\\)', '\\|')
                      or (ere and p[i + 1] in ')|'))
            out.append('$' if anchor else r'\$'); atom = True
        else:
            out.append(c); atom = True
        i += 1
    return ''.join(out)
def _lines(text):
    if text == '':
        return []
    ls = text.split('\n')
    if text.endswith('\n'):
        ls.pop()
    return ls
_FCACHE = {}
def _read1(path):
    import os
    st = os.stat(path)
    key = (st.st_mtime_ns, st.st_size)
    hit = _FCACHE.get(path)
    if hit is not None and hit[0] == key:
        return hit[1]
    lines = _lines(open(path, encoding='utf-8',
                        errors='replace').read())
    _FCACHE[path] = (key, lines)
    return lines
def _read(path):
    import glob as _glob
    if any(c in path for c in '*?['):
        lines = []
        for hit in sorted(_glob.glob(path)):
            lines += _read1(hit)
        return lines
    return _read1(path)
_RXCACHE = {}
def _rx(pat, mode):
    key = (pat, mode)
    rx = _RXCACHE.get(key)
    if rx is None:
        rx = re.compile(_xlate(pat, mode == 'E'),
                        re.I if mode == 'I' else 0)
        _RXCACHE[key] = rx
    return rx
def evaluate(args):
    srcs0 = None; srcs = []; reg = []; i = 0; cur = None
    quiet = bool(args and args[0] == '@q')
    if quiet:
        args = args[1:]
    while i < len(args):
        a = args[i]
        if a == '@f':
            cur = len(srcs)
            srcs.append((args[i + 1], [_read(args[i + 1])])); i += 2
        elif a == '@F':
            cur = len(srcs)
            srcs.append((args[i + 1], [_read(args[i + 2])])); i += 3
        elif a in ('@e', '@t'):
            cur = len(srcs)
            txt = args[i + 2] + ('\n' if a == '@e' else '')
            srcs.append((args[i + 1], [_lines(txt)])); i += 3
        elif a == '@a':
            n = int(args[i + 1]); paths = args[i + 2:i + 2 + n]
            cur = len(srcs)
            srcs.append(('+'.join(paths), [_read(p) for p in paths]))
            i += 2 + n
        elif a == '@+':
            exp, pat = args[i + 1], args[i + 2]; i += 3
            parts = []; labels = []
            while args[i] != '@.':
                if args[i] == '@f':
                    labels.append(args[i + 1])
                    parts.append(_read(args[i + 1])); i += 2
                elif args[i] in ('@e', '@t'):
                    labels.append(args[i + 1])
                    txt = args[i + 2] + ('\n' if args[i] == '@e' else '')
                    parts.append(_lines(txt)); i += 3
                else:
                    labels.append(args[i + 1])
                    parts.append(_read(args[i + 2])); i += 3
            i += 1
            srcs.append(('+'.join(labels), parts))
            reg.append((len(srcs) - 1, pat, exp))
        else:
            reg.append((cur, a, args[i + 1])); i += 2
    bad = []
    for si, pat, exp in reg:
        label, partlist = srcs[si]
        lines = [ln for part in partlist for ln in part]
        mode = exp[-1] if exp[-1] in 'FEIW' else ''
        core = exp[:-1] if mode else exp
        if mode == 'W':
            # 空白归一出现数（287 字面脆弱根治）：
            # 模式与全文空白串（含换行/缩进）同折
            # 单空格后数出现，排版折行不改判据；
            # 计数认出现数非命中行（折行跨行同账）。
            norm = lambda s: re.sub(r'\s+', ' ', s)
            text = norm('\n'.join(lines))
            occ = text.count(norm(pat))
            hits = [1] * occ
        elif mode == 'F':
            hits = [ln for ln in lines if pat in ln]
            occ = sum(ln.count(pat) for ln in lines)
        else:
            rx = _rx(pat, mode)
            _bare = re.sub(r'\[[^\]]*\]', ' ', pat)
            if '\\|' in pat or (mode == 'E' and '|' in _bare):
                _bare = ''
            _runs = []
            for _m in re.finditer(r'[A-Za-z0-9_]{4,}', _bare):
                _run = _m.group(0)
                _next = _bare[_m.end():_m.end() + 1]
                if _next in '*?' or _bare[_m.end():_m.end() + 2] == '\\?':
                    _run = _run[:-1]
                if len(_run) >= 4:
                    _runs.append(_run)
            lit = max(_runs, key=len, default='')
            cand = [ln for ln in lines if lit in ln] \
                if lit and mode != 'I' else lines
            hits = [ln for ln in cand if rx.search(ln)]
            occ = sum(len(rx.findall(ln)) for ln in cand)
        if core == 'P':
            ok = len(hits) > 0; act = len(hits)
        elif core == 'A':
            ok = len(hits) == 0; act = len(hits)
        elif core.startswith('O'):
            act = occ; ok = occ == int(core[1:])
        else:
            m = re.match(r'(=|!=|>=|<=|>|<)(\d+)$', core)
            act = len(hits); n = int(m.group(2))
            ok = {'=': act == n, '!=': act != n, '>=': act >= n,
                  '<=': act <= n, '>': act > n, '<': act < n}[m.group(1)]
        if not ok:
            bad.append(f'  census FAIL {label} {pat!r} want {exp} got {act}')
    return (1 if bad else 0), ([] if quiet else bad)
def _serve():
    inp = sys.stdin.buffer
    out = sys.stdout.buffer
    while True:
        head = inp.readline()
        if not head:
            return
        n = int(head)
        args = []
        for _ in range(n):
            ln = int(inp.readline())
            args.append(inp.read(ln).decode('utf-8', 'replace'))
        try:
            rc, bad = evaluate(args)
        except Exception as e:  # 判据异常不吞：rc 2 + 原因行
            rc, bad = 2, ['  census ERROR %r' % (e,)]
        payload = ('%d\n%d\n' % (rc, len(bad))).encode()
        for b in bad:
            payload += b.encode('utf-8', 'replace') + b'\n'
        out.write(payload)
        out.flush()
if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == '--serve':
        _serve()
    else:
        _rc, _bad = evaluate(sys.argv[1:])
        for _b in _bad:
            print(_b)
        sys.exit(_rc)
