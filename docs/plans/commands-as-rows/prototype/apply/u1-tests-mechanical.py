#!/usr/bin/env python3
# u1-tests-mechanical.py <Fizzygum-tests clone>: the MECHANICAL half of unit 1's test edits -- every place a macro
# finds, makes or asks about a property tool by its CLASS finds, makes or asks about it by its COMMAND, and every
# class tag naming a removed class names the one cell class. Prints what it left: the words (comments, descriptions)
# that still name a removed class, which are reworded by hand (u1-tests-words.py).
import glob, re, sys

T = sys.argv[1]
COMMAND = {
    'Bold': 'bold', 'Italic': 'italic', 'AlignLeft': 'align left', 'AlignCenter': 'align center',
    'AlignRight': 'align right', 'ChangeFont': 'change font', 'IncreaseFontSize': 'increase font size',
    'DecreaseFontSize': 'decrease font size', 'FormatAsCode': 'format as code', 'Undo': 'undo', 'Redo': 'redo',
    'FillColor': 'fill color', 'MoreDecimals': 'more decimals', 'FewerDecimals': 'fewer decimals',
    'SliderInCell': 'slider in cell', 'Templates': 'useful snippets',
}
NAMES = '|'.join(sorted(COMMAND, key=len, reverse=True))
TOOL = re.compile(r'\b(%s)ButtonWdgt\b' % NAMES)
ANY = re.compile(r'\b(?:(?:%s|Align)ButtonWdgt|EditorContentPropertyChangerButtonWdgt)\b' % NAMES)
cmd = lambda m, g=1: '"%s"' % COMMAND[m.group(g)]

MACRO_RULES = [
    # a subject asked whether it IS a tool of a class
    (re.compile(r'\(w instanceof EditorContentPropertyChangerButtonWdgt\) and not \(w instanceof TemplatesButtonWdgt\)'),
     lambda m: '(w instanceof CommandButtonWdgt) and w.commandName isnt "useful snippets"'),
    (re.compile(r'\(c\.glassBoxItem\(\) instanceof UndoButtonWdgt\) and c\.glassBoxItem\(\)\.verb is verb'),
     lambda m: 'c.glassBoxItem()?.commandName is verb'),
    (re.compile(r'when tool instanceof UndoButtonWdgt\)'), lambda m: 'when tool.commandName in ["undo", "redo"])'),
    (re.compile(r'if tool instanceof UndoButtonWdgt then tool\.verb'), lambda m: 'if tool.commandName? then tool.commandName'),
    (re.compile(r'if tool\.verb is "redo" then'), lambda m: 'if tool.commandName is "redo" then'),
    (re.compile(r'(\S+) instanceof (%s)ButtonWdgt\b' % NAMES), lambda m: '%s.commandName is %s' % (m.group(1), cmd(m, 2))),
    (re.compile(r'\?\.constructor is (%s)ButtonWdgt\b' % NAMES), lambda m: '?.commandName is %s' % cmd(m)),
    # the tests' own finders, by class -> by command
    (re.compile(r'\(toolClass\) -> cellsOf\(bar\)\.find \(c\) -> c\.glassBoxItem\(\)\?\.constructor is toolClass'),
     lambda m: '(commandName) -> cellsOf(bar).find (c) -> c.glassBoxItem()?.commandName is commandName'),
    (re.compile(r'\(toolbar, toolClass\) -> cellsOf\(toolbar\)\.find \(c\) -> c\.glassBoxItem\(\)\?\.constructor is toolClass'),
     lambda m: '(toolbar, commandName) -> cellsOf(toolbar).find (c) -> c.glassBoxItem()?.commandName is commandName'),
    (re.compile(r'toolOf = \(klass\) -> (.*)\.find \(tool\) -> tool\?\.constructor is klass'),
     lambda m: 'toolOf = (commandName) -> %s.find (tool) -> tool?.commandName is commandName' % m.group(1)),
    (re.compile(r'\(bar, toolClass\) -> bar\.topWdgtSuchThat \(w\) -> w instanceof toolClass'),
     lambda m: '(bar, commandName) -> bar.topWdgtSuchThat (w) -> w.commandName is commandName'),
    (re.compile(r'\(aBar, aClass\) -> aBar\.topWdgtSuchThat \(w\) -> \(w instanceof aClass\) and'),
     lambda m: '(aBar, commandName) -> aBar.topWdgtSuchThat (w) -> (w.commandName is commandName) and'),
    # a tool found in the world, made, or handed to one of those finders
    (re.compile(r'@findTopWidgetByClassNameOrClass (%s)ButtonWdgt\b' % NAMES),
     lambda m: 'world.topWdgtSuchThat (w) -> w.commandName is %s' % cmd(m)),
    (re.compile(r'\bnew (%s)ButtonWdgt\b' % NAMES), lambda m: 'new CommandButtonWdgt %s' % cmd(m)),
    (re.compile(r'\b(cellHolding|toolOf|toolIn) ((?:[A-Za-z_@.()]+, )*)(%s)ButtonWdgt\b' % NAMES),
     lambda m: '%s %s%s' % (m.group(1), m.group(2), cmd(m, 3))),
    (re.compile(r'\btoolOf\(copy, UndoButtonWdgt\)'), lambda m: 'toolOf(copy, "undo")'),
]

changed, left = 0, []
for f in sorted(glob.glob(T + '/tests/SystemTest_*/SystemTest_*.js')):
    src = open(f, encoding='utf-8').read()
    if not ANY.search(src):
        continue
    out = []
    macro = f.endswith('_automationCommands.js')
    for line in src.split('\n'):
        if macro and not line.lstrip().startswith('#'):
            for rule, to in MACRO_RULES:
                line = rule.sub(to, line)
        elif not macro and re.fullmatch(r'\s*"(?:(?:%s)ButtonWdgt|EditorContentPropertyChangerButtonWdgt)",?' % NAMES, line):
            line = re.sub(r'"[A-Za-z]+"', '"CommandButtonWdgt"', line)
        out.append(line)
    if not macro:   # one tag for the one class: drop a repeated tag line, and the comma of a tag left last in its list
        deduped, seen = [], False
        for line in out:
            if line.strip().rstrip(',') == '"CommandButtonWdgt"':
                if seen:
                    continue
                seen = True
            deduped.append(line)
        out = deduped
        for i, line in enumerate(out):
            if line.strip() == '"CommandButtonWdgt",' and out[i + 1].strip().startswith(']'):
                out[i] = line.rstrip()[:-1]
            if line.strip() == '"CommandButtonWdgt"' and not out[i + 1].strip().startswith(']'):
                out[i] = line.rstrip() + ','
    text = '\n'.join(out)
    if text != src:
        open(f, 'w', encoding='utf-8').write(text)
        changed += 1
    for n, line in enumerate(text.split('\n'), 1):
        for m in ANY.finditer(line):
            left.append('%s:%d: …%s…' % (f.split('/tests/')[1].split('/')[0][11:], n, line[max(0, m.start() - 60):m.end() + 50].strip()))

print('files changed: %d' % changed)
print('mentions left for the words pass: %d' % len(left))
for l in left:
    print('  ' + l)
