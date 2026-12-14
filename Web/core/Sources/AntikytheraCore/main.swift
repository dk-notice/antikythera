// The WebAssembly file's own code is only WebCore's exports: linked as a reactor, this file's
// top level runs once, from `_initialize`, before JavaScript's first call.
import WebCore
