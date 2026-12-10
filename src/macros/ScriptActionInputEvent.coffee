# IMMUTABLE — see the InputEvent header: every field is set at construction and never written again.
# A SCRIPT'S ACTION, IN THE INPUT QUEUE: the second queued event no user produces (AimCheckInputEvent is the
# first). In script mode (MacroToolkit.currentDriveMode; src/macros/CLAUDE.md, "Drive mode") a verb that does its
# intent by public method queues the call as one of these, behind the pointer's arrival at the control its gesture
# would press (MacroToolkit._queueScriptAction), so it runs when the queue drains to it, at the time the press would
# land: everything queued before it has happened by then, and what opens "at the hand" opens where the gesture's
# would. Draining it runs the action, nothing else.
#   WHY A QUEUED EVENT AND NOT A CALL INSIDE THE VERB: the verb runs when it QUEUES, before the pointer has arrived
# and before the events still waiting in the queue have changed the world; a gesture's press acts only when the
# queue drains to it, and the action keeps that order.
#   This class lives in the `harness` part (src/macros is the harness's), which no production profile ships, so it
# is test machinery by placement.
class ScriptActionInputEvent extends InputEvent

  # what the script does: a function of no arguments, run when I drain
  scriptAction: undefined
  # what makes me WAIT, when the gesture's own event would: a function of me, asked each time the drain reaches me
  # (InputEvent.waitsBeforeProcessing) -- a drop's, the release's question whether landing what the hand carries
  # would stamp text whose letters are not in yet (ActivePointerWdgt.landingWouldBakeColdText). Undefined: I never wait.
  waitsWhile: undefined

  constructor: (@scriptAction, time, @waitsWhile) ->
    super true, time

  waitsBeforeProcessing: ->
    (@waitsWhile? @) ? false

  processEvent: ->
    @scriptAction()
