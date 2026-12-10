#!/usr/bin/env python3
"""Translation sheet for the app text (lib/l10n/*.arb). Standard library only.

  python3 scripts/arb_sheet.py export texts.xlsx   # app_en.arb (+ saved translations) -> sheet
  python3 scripts/arb_sheet.py export texts.xlsx --since old.xlsx   # also mark NEW (green) and CHANGED (yellow) texts
  (texts the app does not use are left out; --all keeps them. Texts marked NOT IN THE APP YET stay.)
  python3 scripts/arb_sheet.py import texts.xlsx   # sheet -> app_hi/kn/mr/pa.arb
  python3 scripts/arb_sheet.py selftest

A translator fills the language columns. A text left empty stays English in the
app. A text whose {placeholders} differ from English is rejected and reported.
"""
import json, os, re, sys, tempfile, zipfile
from xml.sax.saxutils import escape
import xml.etree.ElementTree as ET

M = '{http://schemas.openxmlformats.org/spreadsheetml/2006/main}'

L10N = os.path.join(os.path.dirname(__file__), '..', 'lib', 'l10n')
LANGS = [('hi', 'Hindi'), ('kn', 'Kannada'), ('mr', 'Marathi'), ('pa', 'Punjabi')]
HEAD = ['key', 'Where', 'English', 'Notes'] + [n for _, n in LANGS]
WHERE = {'home': 'Home page', 'me': 'Me page', 'project': 'Me page (projects)',
         'gallery': 'Gallery', 'class': 'Activity (cards)', 'chat': 'Activity (TAP Buddy messages)',
         'toast': 'Activity (quiz answer pop-up)', 'settings': 'Settings', 'profile': 'Profile picker',
         'profiles': 'Profile picker', 'welcome': 'Welcome', 'splash': 'Start screen',
         'error': 'Error messages', 'link': 'Opening the link', 'open': 'Opening the link', 'buttons': 'Button', 'toast': 'Activity (quiz answer pop-up)',
         'nav': 'Bottom bar', 'edit': 'Edit profile', 'ask': 'Ask TAP chat', 'switch': 'Me page and Settings', 'button': 'Button', 'header': 'Page header', 'loading': 'Loading'}
EXTRA_SHEET = 'In Figma, not in the app yet'
FLOW_SHEET = 'Chat flow texts'
FLOW_FILE = os.path.join(os.path.dirname(__file__), '..', 'assets', 'flows', 'en', 'activity', 'activity_flow.json')
# The steps of the flow file that the app shows, with a text of their own. The other
# steps are never run (old prototype) or are legacy (AF-008, only for a unit with no
# assignment). Check the code (`_runStep`) before adding a step here.
FLOW_STEPS = ['AF-006', 'AF-011']
REVIEW_SHEET = 'Review - not in Figma'
REVIEW_FILE = os.path.join(os.path.dirname(__file__), 'not_in_figma_review.json')
FIGMA_TEXTS = os.path.join(os.path.dirname(__file__), 'figma_texts_not_in_app.json')

README = [
    'How to fill this sheet',
    'Write the translation in your language column. Leave a cell empty to keep the English text.',
    'Keep words in curly brackets exactly as they are, for example {name}, {points}, {n}. They are replaced by the app.',
    'Keep emoji and line breaks. TAP and TAP Buddy stay as they are.',
    'Buttons are short on purpose. Keep the translation short too.',
    'Some texts change order in other languages. Move the {words} to where they fit your sentence.',
    'Do not change the key and English columns. Save the file as .xlsx.',
    'The sheet has only the texts the app uses or will show soon (NOT IN THE APP YET). Old texts that nothing uses are left out.',
    'The tab "Chat flow texts" has the TAP Buddy lines that live in the flow file (not in the app text file). Words in {{double curly brackets}} are replaced by the app: keep them.',
    'The tab "In Figma, not in the app yet" has texts that the designs show but the app does not have. Translate them now so they are ready. The keys are suggestions.',
    'The tab "Review - not in Figma" lists texts the app uses that Figma does not have, with where the code uses them. It is for review only: fill the last column. Nothing is imported from it.',
    'Colours: yellow rows are CHANGED, green rows are NEW (since the last sheet).',
    'Notes: NEW = a text added since the last sheet. CHANGED = the English changed (the Notes say what it was), please translate again. NOT IN THE APP YET = a text from the designs that the app does not show yet; translate it now so it is ready.',
]

def load(name):
    p = os.path.join(L10N, f'app_{name}.arb')
    return json.load(open(p, encoding='utf-8')) if os.path.exists(p) else {}

def placeholders(text):
    return sorted(set(re.findall(r'\{(\w+)\}', text)))

def where(key):
    word = re.match(r'[a-z]+', key).group(0)
    return WHERE.get(word, '')

def find_unused(en, code):
    """The keys of [en] that [code] (the Dart sources) never mentions, except the
    ones marked NOT IN THE APP YET: those are texts of the designs that the app
    will show later, and they are translated early."""
    out = []
    for k in en:
        if k.startswith('@'): continue
        d = (en.get('@' + k) or {}).get('description') or ''
        if 'NOT IN THE APP YET' in d: continue
        if not re.search(r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(k), code): out.append(k)
    return out

def app_code():
    """All Dart code of the app except the generated texts."""
    root = os.path.join(os.path.dirname(__file__), '..', 'lib')
    parts = []
    for base, dirs, files in os.walk(root):
        if os.path.basename(base) == 'l10n': dirs[:] = []; continue
        for f in files:
            if f.endswith('.dart'): parts.append(open(os.path.join(base, f), encoding='utf-8').read())
    return '\n'.join(parts)

def note(key, en, meta):
    parts = []
    ph = placeholders(en)
    if ph: parts.append('Keep: ' + ', '.join('{%s}' % p for p in ph))
    if '\n' in en: parts.append('Has a line break: keep it')
    d = (meta.get('@' + key) or {}).get('description')
    if d: parts.append(d)
    return '. '.join(parts)

# ---- minimal .xlsx writer and reader ---------------------------------------
def col(n):  # 0 -> A
    s = ''
    n += 1
    while n: n, r = divmod(n - 1, 26); s = chr(65 + r) + s
    return s

STYLE = {None: 1, 'changed': 2, 'new': 3}  # plain, yellow, green

def sheet_xml(rows, widths, marks=None):
    out = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><cols>']
    out += [f'<col min="{i+1}" max="{i+1}" width="{w}" customWidth="1"/>' for i, w in enumerate(widths)]
    out.append('</cols><sheetData>')
    for r, row in enumerate(rows, 1):
        out.append(f'<row r="{r}">')
        style = STYLE[(marks or {}).get(r)]
        for c, v in enumerate(row):
            # The colour covers the whole row, also empty language cells.
            if v == '' or v is None:
                if style != 1 and c < len(HEAD): out.append(f'<c r="{col(c)}{r}" s="{style}"/>')
                continue
            s = f' s="{style}"'
            out.append(f'<c r="{col(c)}{r}" t="inlineStr"{s}><is><t xml:space="preserve">{escape(str(v))}</t></is></c>')
        out.append('</row>')
    out.append('</sheetData></worksheet>')
    return ''.join(out)

STYLES = '<?xml version="1.0" encoding="UTF-8"?><styleSheet xmlns="{ns}spreadsheetml/2006/main"><fonts count="1"><font><sz val="11"/><name val="Calibri"/></font></fonts><fills count="4"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FFFFF2A8"/><bgColor indexed="64"/></patternFill></fill><fill><patternFill patternType="solid"><fgColor rgb="FFD5F0D8"/><bgColor indexed="64"/></patternFill></fill></fills><borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders><cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs><cellXfs count="4"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf><xf numFmtId="0" fontId="0" fillId="2" borderId="0" xfId="0" applyFill="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf><xf numFmtId="0" fontId="0" fillId="3" borderId="0" xfId="0" applyFill="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf></cellXfs></styleSheet>'

def write_xlsx(path, texts, readme, marks=None, extra=None):
    """Sheets: Texts, Read me, then each of [extra] as (name, rows)."""
    extra = extra or []
    ns = 'http://schemas.openxmlformats.org/'
    ct_sheets = ''.join(f'<Override PartName="/xl/worksheets/sheet{i}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>' for i in range(1, 3 + len(extra)))
    wb_sheets = '<sheet name="Texts" sheetId="1" r:id="rId1"/><sheet name="Read me" sheetId="2" r:id="rId2"/>' + ''.join(
        f'<sheet name="{escape(n)}" sheetId="{3 + i}" r:id="rId{4 + i}"/>' for i, (n, _) in enumerate(extra))
    rels = f'<Relationship Id="rId1" Type="{ns}officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="{ns}officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/><Relationship Id="rId3" Type="{ns}officeDocument/2006/relationships/styles" Target="styles.xml"/>' + ''.join(
        f'<Relationship Id="rId{4 + i}" Type="{ns}officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{3 + i}.xml"/>' for i in range(len(extra)))
    files = {
        '[Content_Types].xml': f'<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>{ct_sheets}<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/></Types>',
        '_rels/.rels': f'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="{ns}package/2006/relationships"><Relationship Id="rId1" Type="{ns}officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>',
        'xl/workbook.xml': f'<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="{ns}spreadsheetml/2006/main" xmlns:r="{ns}officeDocument/2006/relationships"><sheets>{wb_sheets}</sheets></workbook>',
        'xl/_rels/workbook.xml.rels': f'<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="{ns}package/2006/relationships">{rels}</Relationships>',
        'xl/styles.xml': STYLES.replace('{ns}', ns),
        'xl/worksheets/sheet1.xml': sheet_xml(texts, [28, 22, 45, 30, 45, 45, 45, 45], marks),
        'xl/worksheets/sheet2.xml': sheet_xml([[r] for r in readme], [110]),
    }
    for i, (name, rows) in enumerate(extra):
        widths = [28, 30, 50, 38, 55, 30, 70, 16] if name == REVIEW_SHEET else [28, 34, 55, 45, 45, 45, 45, 45]
        files[f'xl/worksheets/sheet{3 + i}.xml'] = sheet_xml(rows, widths)
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED) as z:
        for n, c in files.items(): z.writestr(n, c)

def _texts_sheet(z, names, name='Texts'):
    """The file of the sheet named "Texts". A translator may save the file with
    the sheets in another order, so the first sheet is not always the texts."""
    R = '{http://schemas.openxmlformats.org/officeDocument/2006/relationships}'
    try:
        wb = ET.fromstring(z.read('xl/workbook.xml'))
        rels = ET.fromstring(z.read('xl/_rels/workbook.xml.rels'))
        targets = {r.get('Id'): r.get('Target') for r in rels}
        for s in wb.iter(M + 'sheet'):
            if s.get('name') == name:
                t = targets[s.get(R + 'id')].lstrip('/')
                return t if t.startswith('xl/') else 'xl/' + t
    except (KeyError, ET.ParseError):
        pass
    return 'xl/worksheets/sheet1.xml' if name == 'Texts' else None

def read_xlsx(path, name='Texts'):
    """Rows of the first sheet as lists of strings (inline or shared strings)."""
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        shared = []
        if 'xl/sharedStrings.xml' in names:
            root = ET.fromstring(z.read('xl/sharedStrings.xml'))
            for si in root.iter(M + 'si'):
                shared.append(''.join(t.text or '' for t in si.iter(M + 't')))
        file = _texts_sheet(z, names, name)
        if file is None: return []
        sheet = ET.fromstring(z.read(file))
    rows = []
    for row in sheet.iter(M + 'row'):
        cells = {}
        for c in row.iter(M + 'c'):
            letters = re.match(r'[A-Z]+', c.get('r')).group(0)
            idx = 0
            for ch in letters: idx = idx * 26 + ord(ch) - 64
            idx -= 1
            kind = c.get('t')
            if kind == 's': v = shared[int(c.find(M + 'v').text)]
            elif kind == 'inlineStr': v = ''.join(t.text or '' for t in c.iter(M + 't'))
            else:
                v_el = c.find(M + 'v'); v = v_el.text if v_el is not None else ''
            cells[idx] = v or ''
        rows.append([cells.get(i, '') for i in range(max(cells) + 1)] if cells else [])
    return rows

# ---- commands --------------------------------------------------------------
def texts_of(path):
    """key -> English, from a sheet exported earlier."""
    rows = read_xlsx(path)
    return {r[0]: r[2] for r in rows[1:] if len(r) > 2 and r[0]}

def code_by_file():
    """{file name: Dart source} of the app, without the generated texts."""
    root = os.path.join(os.path.dirname(__file__), '..', 'lib')
    out = {}
    for base, dirs, files in os.walk(root):
        if os.path.basename(base) == 'l10n': dirs[:] = []; continue
        for f in files:
            if f.endswith('.dart'): out[f] = out.get(f, '') + open(os.path.join(base, f), encoding='utf-8').read()
    return out

def used_in(key, code_files, limit=3):
    """The Dart files that mention [key], at most [limit] of them."""
    rx = re.compile(r'(?<![A-Za-z0-9_])%s(?![A-Za-z0-9_])' % re.escape(key))
    return ', '.join(sorted(f for f, t in code_files.items() if rx.search(t))[:limit])

def review_rows(en, items, code_files):
    """Rows of the review tab. A key the app no longer has is left out."""
    rows = [['key', 'Where', 'English', 'Group', 'What Figma has instead', 'Used in', 'Code check', 'Keep or drop?']]
    for it in items:
        k = it['key']
        if k not in en: continue
        rows.append([k, where(k), en[k], it['group'], it.get('figma', ''), used_in(k, code_files), it.get('check', ''), ''])
    return rows

def flow_rows(flow, step_ids):
    """Rows of the flow tab: the display text of each step the app shows."""
    rows = [HEAD]
    for s in flow['steps']:
        text = (s.get('display_text') or '').strip()
        if s['step_id'] in step_ids and text:
            rows.append(['flow:' + s['step_id'], 'Activity (TAP Buddy messages, flow file)', text,
                         'Lives in assets/flows/en/activity/activity_flow.json, step ' + s['step_id'] + '. Keep {{words}} as they are.'] + [''] * len(LANGS))
    return rows

def figma_rows(en):
    """Rows of the tab with the Figma texts that the app does not have yet. A text
    the app has since added (same key) is left out."""
    if not os.path.exists(FIGMA_TEXTS): return None
    data = json.load(open(FIGMA_TEXTS, encoding='utf-8'))
    rows = [HEAD]
    for t in data['texts']:
        if t['key'] in en: continue
        rows.append([t['key'], t['where'], t['en'], t.get('note', '')] + [''] * len(LANGS))
    return rows if len(rows) > 1 else None

def export(path, since=None, keep_unused=False):
    en = load('en')
    unused = [] if keep_unused else find_unused(en, app_code())
    keys = [k for k in en if not k.startswith('@') and k not in unused]
    saved = {code: load(code) for code, _ in LANGS}
    old = texts_of(since) if since else None
    rows = [HEAD]
    marks = {}
    for k in keys:
        n = note(k, en[k], en)
        if old is not None:
            if k not in old:
                n = ('NEW. ' + n).strip()
                marks[len(rows) + 1] = 'new'
            elif old[k] != en[k]:
                n = (f'CHANGED (was: {old[k]!r}). ' + n).strip()
                marks[len(rows) + 1] = 'changed'
        rows.append([k, where(k), en[k], n] + [saved[c].get(k, '') for c, _ in LANGS])
    extra = figma_rows(en)
    tabs = [(EXTRA_SHEET, extra)] if extra else []
    if os.path.exists(FLOW_FILE):
        fl = flow_rows(json.load(open(FLOW_FILE, encoding='utf-8')), FLOW_STEPS)
        if len(fl) > 1: tabs.append((FLOW_SHEET, fl))
    review = None
    if os.path.exists(REVIEW_FILE):
        review = review_rows(en, json.load(open(REVIEW_FILE, encoding='utf-8'))['keys'], code_by_file())
        tabs.append((REVIEW_SHEET, review))
    write_xlsx(path, rows, README, marks, extra=tabs or None)
    print(f'{len(keys)} texts written to {path}' + (f', and {len(extra) - 1} Figma texts the app does not have yet on a second tab' if extra else '') + (f', and {len(review) - 1} texts to review on a third tab' if review else ''))
    if unused: print(f'left out, the app does not use them ({len(unused)}): ' + ', '.join(unused) + '  (--all keeps them)')
    if old is not None:
        print('new:', sum(1 for k in keys if k not in old), 'changed:', sum(1 for k in keys if k in old and old[k] != en[k]))

def convert(rows):
    """Sheet rows -> ({code: {key: text}}, [problems])."""
    en = load('en')
    head = rows[0]
    problems, result = [], {}
    for code, name in LANGS:
        if name not in head: continue
        ci = head.index(name)
        out = {}
        for n, row in enumerate(rows[1:], 2):
            key = row[0] if row else ''
            text = row[ci] if len(row) > ci else ''
            if not text.strip(): continue
            if key not in en or key.startswith('@'):
                problems.append(f'row {n}: unknown key {key!r}'); continue
            if placeholders(text) != placeholders(en[key]):
                problems.append(f'{name} row {n} {key}: placeholders {placeholders(text)} should be {placeholders(en[key])}')
                continue
            out[key] = text
        result[code] = out
    return result, problems

def rows_to_import(rows, extra_rows, en):
    """The Texts rows plus the rows of the second tab whose key the app has. A key
    of the second tab that the app does not have yet is ignored: it is not a problem."""
    return rows + [r for r in extra_rows[1:] if r and r[0] in en]

def import_(path):
    en_now = load('en')
    rows = rows_to_import(read_xlsx(path), read_xlsx(path, EXTRA_SHEET), en_now)
    result, problems = convert(rows)
    en = load('en')
    order = [k for k in en if not k.startswith('@') and k in en]
    for code, texts in result.items():
        arb = {'@@locale': code}
        arb.update({k: texts[k] for k in order if k in texts})
        with open(os.path.join(L10N, f'app_{code}.arb'), 'w', encoding='utf-8') as f:
            json.dump(arb, f, indent=2, ensure_ascii=False); f.write('\n')
        print(f'{code}: {len(texts)} of {len(order)} texts translated')
    for p in problems: print('PROBLEM:', p)
    return 1 if problems else 0

def selftest():
    rows = [HEAD, ['navHome', 'Bottom bar', 'Home', '', 'होम', '', '', ''],
            ['classCongratsName', '', 'Congratulations {name}!!!', '', 'बधाई {naam}!', '', '', ''],
            ['chatBackHome', '', 'a & b <c> "d"\nline 2', '', 'x', '', '', '']]
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 't.xlsx')
        write_xlsx(p, rows, README)
        back = read_xlsx(p)
    assert [r[:5] + [''] * (5 - len(r[:5])) for r in back] == [r[:5] for r in rows], back
    ok, problems = convert(rows)
    # NEW and CHANGED rows are coloured (green and yellow), the others are not.
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'm.xlsx')
        write_xlsx(p, rows, README, marks={2: 'new', 3: 'changed'})
        with zipfile.ZipFile(p) as z:
            sheet = z.read('xl/worksheets/sheet1.xml').decode()
            assert 'patternType="solid"' in z.read('xl/styles.xml').decode()
        assert re.search(r'<c r="A2"[^>]* s="3"', sheet) and re.search(r'<c r="A3"[^>]* s="2"', sheet), sheet
        assert re.search(r'<c r="A4"[^>]* s="1"', sheet)
        assert [r[:5] + [''] * (5 - len(r[:5])) for r in read_xlsx(p)] == [r[:5] for r in rows]
    # A second tab (texts of the designs the app does not have yet) is written and
    # read back. Its rows are imported only when the app has the key.
    extra = [HEAD, ['figmaOnly', 'Event', 'Join', 'a note', 'जुड़ें', '', '', ''],
             ['navHome', 'Bottom bar', 'Home', '', 'होम (tab 2)', '', '', '']]
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'x.xlsx')
        write_xlsx(p, rows, README, extra=[(EXTRA_SHEET, extra)])
        assert read_xlsx(p, EXTRA_SHEET)[1][:3] == ['figmaOnly', 'Event', 'Join']
        assert read_xlsx(p)[1][0] == 'navHome'  # the Texts tab is still first
        assert len(zipfile.ZipFile(p).namelist()) == len(set(zipfile.ZipFile(p).namelist()))
    # Texts of the chat flow file that the app shows go on their own tab.
    flow = {'steps': [{'step_id': 'AF-006', 'display_text': 'Make it 👇'}, {'step_id': 'AF-007', 'display_text': ''},
                      {'step_id': 'AF-001', 'display_text': 'never shown'}, {'step_id': 'AF-011', 'display_text': 'Quiz done!'}]}
    fr = flow_rows(flow, ['AF-006', 'AF-007', 'AF-011'])
    assert [r[0] for r in fr[1:]] == ['flow:AF-006', 'flow:AF-011'] and fr[1][2] == 'Make it 👇', fr
    assert fr[0] == HEAD and len(fr[1]) == len(HEAD)
    # Excel refuses a tab name with : \\ / ? * [ ] or over 31 letters, and renames the
    # tab (to "Sheet5"). Every tab name of the sheet must be valid.
    for name in ('Texts', 'Read me', EXTRA_SHEET, FLOW_SHEET, REVIEW_SHEET):
        assert 0 < len(name) <= 31 and not set(name) & set('[]:*?/\\'), name
    # The review tab lists where each text is used in the code.
    code_files = {'a_screen.dart': 'Text(l10n.alpha)', 'b_card.dart': 'l.alpha + l.beta', 'c.dart': 'l10n.alphabet'}
    assert used_in('alpha', code_files) == 'a_screen.dart, b_card.dart', used_in('alpha', code_files)
    assert used_in('gamma', code_files) == ''
    rv = review_rows({'alpha': 'A', 'beta': 'B'}, [{'key': 'alpha', 'group': 'g', 'figma': 'f', 'check': 'chk'}, {'key': 'gone', 'group': 'g', 'figma': ''}], code_files)
    assert [r[0] for r in rv[1:]] == ['alpha'] and rv[1][2] == 'A' and rv[1][5] == 'a_screen.dart, b_card.dart' and rv[1][6] == 'chk' and rv[0][-1] == 'Keep or drop?', rv
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'r.xlsx')
        write_xlsx(p, rows, README, extra=[(EXTRA_SHEET, extra), (REVIEW_SHEET, rv)])
        assert read_xlsx(p, REVIEW_SHEET)[1][0] == 'alpha' and read_xlsx(p, EXTRA_SHEET)[1][0] == 'figmaOnly'
    merged = rows_to_import(rows, extra, {'navHome': 'x'})
    assert [r[0] for r in merged[1:]][-1:] == ['navHome'] and all(r[0] != 'figmaOnly' for r in merged[1:]), merged
    # A text the code never uses is dropped from the sheet. One marked NOT IN THE
    # APP YET stays (the design shows it, the app will). A used one stays.
    en = {'a': 'x', 'b': 'y', 'c': 'z', '@c': {'description': 'NOT IN THE APP YET (design M-X)'}}
    assert find_unused(en, 'Text(l10n.a)') == ['b']
    assert find_unused(en, 'l10n.a, l10n.ab') == ['b']  # a longer name is not a use of b
    assert find_unused(en, 'l10n.a + l.b') == []  # both are used
    assert ok['hi']['navHome'] == 'होम'
    assert 'classCongratsName' not in ok['hi'] and len(problems) == 1, problems
    print('selftest ok')

if __name__ == '__main__':
    cmd, *arg = sys.argv[1:] or ['']
    if cmd == 'export' and arg:
        since = arg[arg.index('--since') + 1] if '--since' in arg else None
        export(arg[0], since, keep_unused='--all' in arg)
    elif cmd == 'import' and arg: sys.exit(import_(arg[0]))
    elif cmd == 'selftest': selftest()
    else: print(__doc__); sys.exit(2)
