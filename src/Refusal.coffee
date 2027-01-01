# Refusal -- WHAT A STEP THROWS WHEN IT WILL NOT ACT, in the words a person reads: a name no new member
# can take, a name no category can have, a class something still stands on, a widget that is the only
# one of its kind. The step changes nothing and throws me, so whoever asked hears why in the one way a
# program hears anything: a script catches me (`error instanceof Refusal`), or, through a promise it was
# answered (world.changeMethod, world.loadWorld, world.loadWidget), reads me as the rejection's reason; a person's gesture catches me and says my words in a bubble beside the
# hand (Refusal.saidBy), the bubble the gesture said before the step threw.
#   My message is placed for that bubble: its line breaks are the bubble's, and a name it opens with is
# quoted (MemberRef.whyNameCannotBeTaken says why). A step that has nothing to do -- a rename to the
# name a member already has -- is no refusal: it answers false and throws nothing.
#   Everything else a step throws is no refusal and is not said as one: code that does not compile
# (isCompileError, which the saving gesture reports beside the hand, Widget._savingTypedCode), and a
# fault, which reaches the Error log.
#
#   A SerializationError is a Refusal too (it extends me): the walkers refusing a save, a load or a copy
# (a file this build cannot restore, a value a copy cannot carry), said by the same seat.
#
# DELIBERATELY a plain class (NOT `extends Error`), as FormulaError is: the boot-time dependency finder
# (src/boot/dependencies-finding.coffee) reads an `extends X` as a load-order edge, and Error is no class
# of the page's. I carry what a catch reads -- a `.name`, the `.message`, a best-effort `.stack` taken
# from an inner Error -- and print as my message.
class Refusal

  # THE STEP'S REFUSAL, where there is one: thrown when `reason`, words placed for a bubble (a step's
  # `why…` answer), is given, nothing done where it is undefined. The one line every step opens its
  # guard with.
  @throwIfAny: (reason) ->
    throw new Refusal reason  if reason?
    return

  # A PERSON'S GESTURE TAKING A STEP THAT MAY REFUSE, made by `widget` (a list's Add…, Rename…, Remove, the
  # menu's Duplicate, a file opened): `step` run, and what it answered answered; a Refusal it throws said by
  # `widget` as the bubble beside the hand (Widget.inform: centred at the hand whoever says it), in its own
  # words (toString: a SerializationError opens with what failed, "Cannot load this file: "), and
  # undefined answered, so the gesture goes no further, as after a step that did nothing. A step that WAITS
  # answers a promise (a file that needs a lazy part first), and its rejection is said the same way: the
  # gesture then answers that promise, which settles to the step's answer or to undefined. Anything else
  # the step throws or rejects with is no refusal and goes on up: code that does not compile to the saving
  # gesture's own report, a fault to the Error log. The one seat where a thrown refusal becomes what a
  # person reads.
  @saidBy: (widget, step) ->
    said = (error) ->
      throw error  unless error instanceof Refusal
      widget.inform error.toString()
      undefined
    try
      answer = step()
    catch error
      return said error
    return answer  unless typeof answer?.then is "function"
    answer.catch said

  constructor: (@message) ->
    @name = "Refusal"
    try
      @stack = (new Error @message).stack
    catch
      @stack = undefined

  # my words, as a bubble and a rejection's reason print them
  toString: -> @message
