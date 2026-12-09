# before monkey-patching, consider whether you could/should
# just create a class that extends this one, and has the extra
# functionality that you want

# removes the elements IN PLACE, i.e. the
# array IS modified
# Also note that the array changes length, so it
# can be messy to use while iterating on it
Array::remove = (theElement) ->
  index = @indexOf theElement
  if index isnt -1
    @splice index, 1
  return @
