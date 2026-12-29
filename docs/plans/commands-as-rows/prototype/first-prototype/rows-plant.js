// THE PROTOTYPE OF "a toolbar's property tool is a ROW, not a class" (the unification survey's §6, its first
// question), on TODAY's build, no source change: a page plant.
//
// The seventeen property-tool classes (EditorContentPropertyChangerButtonWdgt's family) are EMPTIED: every
// member each one declares is deleted from its prototype, so nothing of its own is left but its name. One generic
// implementation on the family's base then answers for all of them from the table below, one row a tool.
// If the suite passes on this page, one class and seventeen rows of data do what the seventeen classes do.
// (The classes keep their NAMES here only so that the tests that find a cell by its class still find it: the
// measurement is of behaviour, and how many tests name a class is counted apart.)
//
// A ROW says:
//   words        what the cell's hover says
//   face         the icon appearance class its cell is drawn by;  pictureFace: its face fills the mark box
//   needs        the member a subject must offer for the tool to act on it
//   and ONE act:
//     does (+ with)   call this method of the subject (with these arguments)
//     flag            {field, set, on, off}: set the field to `on` unless it is `on` already, then to `off`;
//                     the cell is lit while the field is `on`
//     steps           {from, by, to}: read `from`, compute the next value, hand it to the setter `to`
//     choice          {title, entries, field, set}: open a menu of the values, the current one ticked
//     launches        an app's class: a tool with no subject
//   lit          {field, is}: the cell is lit while the subject's field is this value
//   subject      'undo' (with `can`): what an undo acts on, while it can;  inStack: the alignment a widget
//                standing in a document's column takes when the subject offers no such method
// Rides the plant rail: --prelude=<abs>/rows-plant.js ; prints "COMMAND_ROWS installed <n> rows" once applied.
;(function () {
  var ROWS = function () {
    var up = function (size) { return size < 12 ? size + 1 : size < 28 ? size + 2 : size < 36 ? 36 : size < 48 ? 48 : size < 72 ? 72 : size < 80 ? 80 : size + 10; };
    var down = function (size) { return size > 90 ? size - 10 : size > 80 ? 80 : size > 72 ? 72 : size > 48 ? 48 : size > 36 ? 36 : size > 28 ? 28 : size > 12 ? size - 2 : size - 1; };
    var yes = function () { return true; }, no = function () { return false; };
    return {
      ChangeFontButtonWdgt:       { words: 'change font', face: 'ChangeFontIconAppearance', needs: 'setFontName',
                                    choice: { title: 'Fonts', entries: function () { return StringWdgt.fontStackMenuEntries(); }, field: 'fontName', set: 'setFontName' } },
      BoldButtonWdgt:             { words: 'bold', face: 'BoldIconAppearance', needs: 'setBold', flag: { field: 'isBold', set: 'setBold', on: yes, off: no } },
      ItalicButtonWdgt:           { words: 'italic', face: 'ItalicIconAppearance', needs: 'setItalic', flag: { field: 'isItalic', set: 'setItalic', on: yes, off: no } },
      FormatAsCodeButtonWdgt:     { words: 'format as code', face: 'FormatAsCodeIconAppearance', needs: 'setFontName',
                                    flag: { field: 'fontName', set: 'setFontName', on: function (s) { return s.monoFontStack; }, off: function (s) { return s.justArialFontStack; } } },
      IncreaseFontSizeButtonWdgt: { words: 'increase font size', face: 'IncreaseFontSizeIconAppearance', needs: 'originallySetFontSize', steps: { from: 'originallySetFontSize', by: up, to: 'setFontSize' } },
      DecreaseFontSizeButtonWdgt: { words: 'decrease font size', face: 'DecreaseFontSizeIconAppearance', needs: 'originallySetFontSize', steps: { from: 'originallySetFontSize', by: down, to: 'setFontSize' } },
      AlignLeftButtonWdgt:        { words: 'align left', face: 'AlignLeftIconAppearance', needs: 'alignLeft', does: 'alignLeft', lit: { field: 'horizontalAlignment', isAlignment: 'LEFT' }, inStack: 'LEFT' },
      AlignCenterButtonWdgt:      { words: 'align center', face: 'AlignCenterIconAppearance', needs: 'alignCenter', does: 'alignCenter', lit: { field: 'horizontalAlignment', isAlignment: 'CENTER' }, inStack: 'CENTER' },
      AlignRightButtonWdgt:       { words: 'align right', face: 'AlignRightIconAppearance', needs: 'alignRight', does: 'alignRight', lit: { field: 'horizontalAlignment', isAlignment: 'RIGHT' }, inStack: 'RIGHT' },
      TemplatesButtonWdgt:        { words: 'useful snippets', face: 'TemplatesIconAppearance', launches: 'TemplatesApp' },
      UndoButtonWdgt:             { words: 'undo', face: 'UndoIconAppearance', needs: 'undo', does: 'undo', subject: 'undo', can: 'canUndo' },
      RedoButtonWdgt:             { words: 'redo', face: 'RedoIconAppearance', needs: 'redo', does: 'redo', subject: 'undo', can: 'canRedo' },
      FillColorButtonWdgt:        { words: 'fill color', face: 'PaintBucketIconAppearance', pictureFace: true, needs: 'pickFillColor', does: 'pickFillColor' },
      SliderInCellButtonWdgt:     { words: 'slider in cell', face: 'SliderNodeIconAppearance', pictureFace: true, needs: 'enterSource', does: 'enterSource', with: ['new SliderWdgt 1, 100, 50, 1'] },
      MoreDecimalsButtonWdgt:     { words: 'more decimals', face: 'MoreDecimalsIconAppearance', needs: 'decimalsShown', steps: { from: 'decimalsShown', by: function (n) { return n + 1; }, to: 'setDecimals' } },
      FewerDecimalsButtonWdgt:    { words: 'fewer decimals', face: 'FewerDecimalsIconAppearance', needs: 'decimalsShown', steps: { from: 'decimalsShown', by: function (n) { return n - 1; }, to: 'setDecimals' } }
    };
  };
  var EMPTIED = ['AlignButtonWdgt'];   // a class between the base and three of the tools: emptied too, and it has no row

  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var rows = ROWS(), names = Object.keys(rows);
    var needs = names.concat(EMPTIED, ['EditorContentPropertyChangerButtonWdgt', 'StringWdgt', 'MenuWdgt', 'MenuRowReflectionSpec', 'ToolbarWdgt', 'Refusal', 'AlignmentSpecHorizontal', 'Point', 'TemplatesApp']);
    names.forEach(function (n) { needs.push(rows[n].face); });
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 12000) { clearInterval(t); console.error('COMMAND_ROWS_FAILED: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var Base = EditorContentPropertyChangerButtonWdgt, P = Base.prototype, has = Object.prototype.hasOwnProperty;
      var rowOf = function (tool) { var name = tool && tool.constructor && tool.constructor.name; return has.call(rows, name) ? rows[name] : undefined; };

      // 1. EMPTY the seventeen classes (and the one between): every member a class declares goes
      var removed = {};
      names.concat(EMPTIED).forEach(function (name) {
        var proto = window[name].prototype; removed[name] = [];
        Object.getOwnPropertyNames(proto).forEach(function (key) { if (key !== 'constructor') { removed[name].push(key); delete proto[key]; } });
      });

      // 2. ONE implementation, on the base, reading the row
      var field = function (name, whenNoRow, fromRow) {
        var own = has.call(P, name) ? P[name] : whenNoRow;
        Object.defineProperty(P, name, {
          configurable: true, enumerable: true,
          get: function () { var row = rowOf(this); return row ? fromRow.call(this, row) : own; },
          // a class that declares this member itself (one a test writes, say) keeps its own
          set: function (value) { Object.defineProperty(this, name, { value: value, writable: true, configurable: true, enumerable: true }); }
        });
      };
      field('toolTipMessage', undefined, function (row) { return row.words; });
      field('verb', undefined, function (row) { return row.needs; });
      field('drawsFaceInToolMarkBox', false, function (row) { return row.pictureFace === true; });

      var litValue = function (row, subject) {
        if (row.flag) return row.flag.on(subject);
        return AlignmentSpecHorizontal[row.lit.isAlignment];
      };
      var isActive = function () {
        var row = rowOf(this), subject;
        if (row.flag) {
          subject = this._subjectOfferingMyVerb();
          if (subject == null) return false;
          var on = row.flag.on(subject);
          return on != null && subject[row.flag.field] === on;
        }
        subject = this._styleSubject();
        return this._offersMyVerb(subject) && subject[row.lit.field] === litValue(row, subject);
      };
      // a tool with no state answers nothing about being active, as before (an overflow row ticks only for one that does)
      field('isActiveTool', undefined, function (row) { return row.flag || row.lit ? isActive : undefined; });

      var wrap = function (name, generic) {
        var inherited = P[name];
        P[name] = function () { var row = rowOf(this); return row ? generic.apply(this, [row].concat([].slice.call(arguments))) : inherited.apply(this, arguments); };
      };
      wrap('createAppearance', function (row) { return new window[row.face](this); });
      wrap('_subjectOfferingMyVerb', function (row) {
        var subject;
        if (row.subject === 'undo') {
          subject = world.undoSubject(ToolbarWdgt.hostWindowOf(this));
          return subject != null && typeof subject[row.can] === 'function' && subject[row.can]() === true ? subject : undefined;
        }
        subject = this._styleSubject();
        if (this._offersMyVerb(subject)) return subject;
        if (row.inStack) {
          var focus = world.editableEditorFocus(ToolbarWdgt.hostWindowOf(this)), root = focus != null ? focus.findRootForGrab() : undefined, spec = root != null ? root.layoutSpec : undefined;
          if (spec != null && typeof spec.isStackElementActive === 'function' && spec.isStackElementActive()) return spec;
        }
        return undefined;
      });
      wrap('hasSomethingToActOn', function (row) { return row.launches ? true : (!this.destroyed && this._subjectOfferingMyVerb() != null); });
      wrap('activated', function (row) {
        var self = this, subject;
        if (row.launches) { (new window[row.launches]()).launch(); return; }
        subject = this._subjectOfferingMyVerb();
        if (subject != null) Refusal.saidBy(this, function () { return self._actOn(subject); });
      });
      wrap('_actOn', function (row, subject) {
        if (row.choice) { (this._myOpenChoiceMenu(row) || this._newChoiceMenu(row)).popUp(this.localPointToScreen(this.position()).round().subtract(new Point(80, 0)), world); return; }
        if (row.flag) { var on = row.flag.on(subject); subject[row.flag.set](subject[row.flag.field] !== on ? on : row.flag.off(subject)); return; }
        if (row.steps) { subject[row.steps.to](row.steps.by(subject[row.steps.from])); return; }
        if (row.inStack && !this._offersMyVerb(subject)) { subject.element.alignInStack(row.inStack); return; }
        subject[row.does].apply(subject, row.with || []);
      });

      // a CHOICE's menu: the values, the current one ticked, each row enabled while the tool has something to act on
      P.currentChoice = function () { var row = rowOf(this), subject = this._styleSubject(); return subject != null ? subject[row.choice.field] : undefined; };
      P.chooseFromMenu = function (ignored1, ignored2, value) { var row = rowOf(this), subject = this._styleSubject(); if (subject != null && typeof subject[row.choice.set] === 'function') subject[row.choice.set](value); };
      P._myOpenChoiceMenu = function (row) {
        var self = this, found;
        world.openPopUps.forEach(function (each) { if (!found && each.widgetOpeningThePopUp === self && each.title === row.choice.title && !each.destroyed && !each.isOrphan()) found = each; });
        return found;
      };
      P._newChoiceMenu = function (row) {
        var self = this, announcer = ToolbarWdgt.toolbarOf(this) || world;
        var menu = new MenuWdgt(this, { target: this, title: row.choice.title });
        var enabled = MenuRowReflectionSpec.enabledWhile(this, 'hasSomethingToActOn', true, { announcedBy: announcer });
        row.choice.entries().forEach(function (entry) {
          menu.addMenuItem(entry[1], self, 'chooseFromMenu', { arg1: entry[0], reflection: MenuRowReflectionSpec.tickWhen(self, 'currentChoice', entry[0], entry[1], { announcedBy: announcer }), enablement: enabled });
        });
        return menu;
      };

      var count = 0; Object.keys(removed).forEach(function (n) { count += removed[n].length; });
      window.COMMAND_ROWS_REMOVED = removed;
      console.log('COMMAND_ROWS installed ' + names.length + ' rows; ' + count + ' members removed from ' + Object.keys(removed).length + ' classes');
    } catch (e) { console.error('COMMAND_ROWS_FAILED ' + (e && e.stack || e)); }
  }, 5);
})();
