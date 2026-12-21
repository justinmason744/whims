#!/bin/sh
# Stitches the board into one file: index.html
cd "$(dirname "$0")"
{ cat src/head.html; cat src/body.html 2>/dev/null; cat src/pal.js; cat src/mesh.js; cat src/chars.js; cat src/screens1.js; cat src/screens2.js; cat src/r8.js; cat src/tail.js; echo '})();</script></body></html>'; } > index.html
echo built $(wc -c < index.html) bytes
