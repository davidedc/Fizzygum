'use strict';
// THE PLANTS, BY THE UNIT WHOSE TREE FIRST HOLDS BOTH THE PIECE AND THE TEST THAT NOTICES IT.
// A row: [plant (a file beside this one, without .js), the test that must notice it, words of the claim that must
// fail, extra runner flags]
const ART = 'SystemTest_macroEveryPieceOfArtIsMadeByItsRow', SIZE = 'SystemTest_macroToolCellHandsOutOneSizeHoweverTaken';
const REFUSED = 'SystemTest_macroRefusedToolCopyIsNotCarried', LISTS = 'SystemTest_macroInspectorBodyStandsBelowItsLists';
const OVER = 'SystemTest_macroOverflowRowNamesAPieceOfArtAsItsCellDoes';
module.exports = {
  u1: [
    ['u1-art-is-copied-from-its-picture', ART, 'with the picture in the cell made red'],
    ['u1-art-row-at-another-size', ART, "the Slides toolbar's pieces of art"],
    ['u1-art-has-no-hover-words', ART, "the Slides toolbar's pieces of art"],
    ['u1-art-cell-shows-no-picture', ART, 'the premise: the Slides toolbar shows twenty cells of art'],
    ['u1-a-roster-name-dropped', ART, 'the premise: the Slides toolbar shows twenty cells of art'],
    ['u1-persons-tool-gets-no-lid', SIZE, 'the second toolbar'],
    ['u1-persons-tool-gets-no-lid', REFUSED, 'the person is told why'],
    ['u1/inspector--a-growing-list-moves-its-rows', LISTS, 'the member list'],
  ],
  u2: [
    ['u2-overflow-row-named-by-the-tool', OVER, 'each row is named as a pointer resting on its cell is told'],
  ],
};
