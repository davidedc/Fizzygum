# A SEEDED RANDOM SOURCE: the same seed answers the same numbers, in the same order, on every engine -- the
# house's ONE random source wherever what it draws must come out the same again: a plot's sample data, a
# paint tool's spray (CanvasGlassTopWdgt.random). Never Math.random, whose numbers are the engine's and
# differ at every run. My numbers are exact; what a reader computes from them is its own (a plot's normal
# samples take a logarithm and a cosine of them, GraphsPlotsChartsWdgt.seeded_randn_bm).
#   INTEGER STEPS ONLY (mulberry32): the state is one 32-bit integer, each step adds a constant and mixes the
# sum with integer multiplies (Math.imul, the exact low 32 bits of the product) and shifts, and the answer is
# that integer over 2^32, one exact division. Every operation is exact, so every engine answers the same bits
# -- trigonometry or a logarithm would not (their last bits are each engine's own).

class SeededRandom

  # MY STATE: one 32-bit integer, the seed I was made with, stepped at every number drawn (next)
  _state: 0

  #: initialization

  # `seed` is any number, taken as a 32-bit integer
  constructor: (seed) ->
    @_state = seed | 0

  #: random numbers

  # THE NEXT NUMBER, in [0, 1): my state stepped, then mixed into 32 bits that are read over 2^32
  next: ->
    @_state = (@_state + 0x6D2B79F5) | 0
    mixed = Math.imul @_state ^ (@_state >>> 15), @_state | 1
    mixed ^= mixed + Math.imul(mixed ^ (mixed >>> 7), mixed | 61)
    ((mixed ^ (mixed >>> 14)) >>> 0) / 4294967296
