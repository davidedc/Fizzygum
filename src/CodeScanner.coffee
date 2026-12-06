# WHAT EACH CHARACTER OF A COFFEESCRIPT TEXT IS, for a text that shows its code in its looks
# (TextWdgt.codeLooks): a comment, a string (a regex too), a constant (a number, Infinity, NaN, a
# boolean, undefined, null), a keyword (an arrow too), the name a line defines as a function, or
# plain. ONE pass of ONE pattern over the text, then one of a second pattern for the definitions, and
# neither ever refuses a text: code half typed is read as far as it goes (an unclosed block comment or
# block string runs to the text's end, an unclosed quote to its line's). It reads what a person
# sees, not what the compiler means: the compiler's own lexer refuses a text with an open quote or
# bracket, so the looks would vanish at every keystroke inside a string being typed. Measured against
# that lexer character by character over the whole tree, the two differ on 0.0025% of it: code inside
# a string's "#{...}", which I leave plain, and a variable named `own`, which I read as the keyword
# (buildSystem/census-code-scanner.js measures it; run it after any change to me).
#   Class-side members only, as TextSlots has: there is no instance of me.
class CodeScanner

  @PLAIN: 0
  @COMMENT: 1
  @STRING: 2
  @CONSTANT: 3
  @KEYWORD: 4
  @DEFINITION: 5

  # The pattern's alternatives, tried in this order at each place; the group that matched says what
  # was found (_kindOf).
  @_TOKEN: new RegExp [
    '(###(?!#)[\\s\\S]*?(?:###|$))'                               # 1 a block comment
    '(#.*)'                                                        # 2 a line comment
    '("""[\\s\\S]*?(?:"""|$)|\'\'\'[\\s\\S]*?(?:\'\'\'|$))'        # 3 a block string
    '("(?:\\\\.|[^"\\\\\\n])*(?:"|(?=\\n)|$)|\'(?:\\\\.|[^\'\\\\\\n])*(?:\'|(?=\\n)|$))'  # 4 a string, on its line
    '(\\/\\/\\/[\\s\\S]*?(?:\\/\\/\\/[gimsuy]*|$))'                # 5 a block regex
    '(\\/(?![\\s=])(?:\\\\.|\\[(?:\\\\.|[^\\]\\n\\\\])*\\]|[^\\/\\n\\\\\\[])+\\/[gimsuy]*)'  # 6 a regex, or two divisions
    '(0[xXbBoO][\\da-fA-F_]+|\\d[\\d_]*(?:\\.\\d[\\d_]*)?(?:[eE][+-]?\\d+)?)'  # 7 a number
    '(@(?:[A-Za-z_$][\\w$]*)?)'                                    # 8 @ and the member it names
    '([A-Za-z_$][\\w$]*)'                                          # 9 a word
    '(->|=>)'                                                      # 10 an arrow
  ].join("|"), "g"

  @_KEYWORD: /^(?:if|else|unless|then|for|in|of|while|until|loop|break|continue|return|switch|when|try|catch|finally|throw|class|extends|super|new|delete|typeof|instanceof|and|or|not|is|isnt|this|do|yield|await|by|own)$/

  # The words that name a value, as a number does.
  @_CONSTANT_WORD: /^(?:true|false|yes|no|on|off|undefined|null|Infinity|NaN)$/

  # The words a regex may follow where a name would be followed by a division.
  @_WORD_BEFORE_A_REGEX: /^(?:if|else|unless|then|for|in|of|while|until|return|switch|when|throw|new|delete|typeof|instanceof|and|or|not|is|isnt|do|yield|await|by)$/

  # A line that DEFINES a function: its first name, then ":" or "=", then the function's parameters,
  # if any, and its arrow (`name: (a, b) ->`, `name = =>`, `@name: ->`).
  @_DEFINITION: /^[ \t]*(@?[A-Za-z_$][\w$]*)[ \t]*[:=][ \t]*(?:\([^)\n]*\)[ \t]*)?[-=]>/gm

  # THE KIND OF EACH CHARACTER OF `text`: one kind per UTF-16 unit, so a slot of the text indexes it.
  @kindsOf: (text) ->
    kinds = new Uint8Array text.length
    pattern = CodeScanner._TOKEN
    pattern.lastIndex = 0
    while (match = pattern.exec text)?
      kind = CodeScanner._kindOf match, text
      if kind?
        kinds.fill kind, match.index, pattern.lastIndex  if kind isnt CodeScanner.PLAIN
        CodeScanner._leaveInterpolationsPlain kinds, match  if kind is CodeScanner.STRING and match[0][0] is '"'
      else
        # a "/" that divides: only it is passed, so what follows it is read afresh
        pattern.lastIndex = match.index + 1
    CodeScanner._markDefinitions kinds, text
    kinds

  # What `match` found, or undefined for a "/" that divides. A member (@name) is plain: matched whole
  # so that the name it holds is never read as a keyword (`@then`).
  @_kindOf: (match, text) ->
    return CodeScanner.COMMENT  if match[1]? or match[2]?
    return CodeScanner.STRING  if match[3]? or match[4]? or match[5]?
    if match[6]?
      return if CodeScanner._aRegexMayStartAt text, match.index then CodeScanner.STRING else undefined
    return CodeScanner.CONSTANT  if match[7]?
    return CodeScanner.PLAIN  if match[8]?
    return CodeScanner.KEYWORD  if match[10]?
    CodeScanner._kindOfWord match[9], text, match.index

  # A word is a keyword or a constant only where it stands as one: not a property (after one "." or
  # a "::"; the dots of a range or a splat make no property), and not an object's key (before a ":").
  @_kindOfWord: (word, text, index) ->
    before = text.slice Math.max(0, index - 2), index
    return CodeScanner.PLAIN  if before is "::" or (before[before.length - 1] is "." and before isnt "..")
    return CodeScanner.PLAIN  if /^[ \t]*:(?!:)/.test text.slice index + word.length, index + word.length + 8
    return CodeScanner.KEYWORD  if CodeScanner._KEYWORD.test word
    return CodeScanner.CONSTANT  if CodeScanner._CONSTANT_WORD.test word
    CodeScanner.PLAIN

  # May the "/" at `index` open a regex? The compiler's own rule, read off the text before it: after
  # nothing, an operator or an opener, yes; after a value (a name, a closer) only when a space
  # parts them (the pattern has already seen that no space follows the "/" and that it closes on its
  # line); after a number or a string, never.
  @_aRegexMayStartAt: (text, index) ->
    lineStart = text.lastIndexOf("\n", index - 1) + 1
    before = text.slice lineStart, index
    trimmed = before.replace /[ \t]+$/, ""
    return true  if trimmed is ""
    spaced = trimmed.length < before.length
    last = trimmed[trimmed.length - 1]
    word = /[A-Za-z_$][\w$]*$/.exec(trimmed)?[0]
    if word?
      return true  if CodeScanner._WORD_BEFORE_A_REGEX.test(word) and not /[.@]$/.test trimmed.slice 0, trimmed.length - word.length
      return spaced
    return false  if /[\d"'}]/.test last
    return spaced  if /[)\]?@]/.test last
    true

  # The code a double-quoted string interpolates ("#{...}") is not string: each interpolation the
  # string holds, from its "#{" to the "}" that closes it, is left plain.
  @_leaveInterpolationsPlain: (kinds, match) ->
    string = match[0]
    from = string.indexOf '#{'
    while from >= 0
      depth = 0
      to = from + 1
      while to < string.length
        depth++  if string[to] is "{"
        depth--  if string[to] is "}"
        to++
        break  if depth is 0
      kinds.fill CodeScanner.PLAIN, match.index + from, match.index + to
      from = string.indexOf '#{', to
    return

  # The name each line that defines a function defines (_DEFINITION) is a DEFINITION, where the
  # pass before left it plain: a line inside a comment or a string defines nothing.
  @_markDefinitions: (kinds, text) ->
    pattern = CodeScanner._DEFINITION
    pattern.lastIndex = 0
    while (match = pattern.exec text)?
      from = match.index + match[0].indexOf match[1]
      kinds.fill CodeScanner.DEFINITION, from, from + match[1].length  if kinds[from] is CodeScanner.PLAIN
    return
