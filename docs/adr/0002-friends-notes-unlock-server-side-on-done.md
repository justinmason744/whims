# Friends' notes unlock on the server, only after you're done

You can read a friend's note for a day only if you have a Done for that day. Row-level security enforces this, and blurred previews come from a separate view that returns only tiny blurred thumbnails. We chose this over hiding notes in the app because a client-side blur can be bypassed, and seeing friends' notes is the reason to do the whim yourself. Cost: the friends query depends on your own Done being synced first, so marking Done writes to the server before the list loads.
