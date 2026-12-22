"""`String.find` as a plain index on every Mojo release we build with.

Mojo 1.1.0 returns `Int` (-1 = not found); 1.3.0 returns `Optional[Int]`.
Comparing the new result with -1 still compiles but is always "not equal"
(`None != Optional(-1)`), so an unported `find(x) != -1` reports a match for
text that is absent. Call `find_index` here, or `needle in hay` for a yes/no
answer; never compare `find()` with -1 directly.
"""


def _index(found: Int) -> Int:
    return found


def _index(found: Optional[Int]) -> Int:
    return found.or_else(-1)


def find_index(hay: String, needle: String, start: Int = 0) -> Int:
    """Byte offset of `needle` in `hay` at or after `start`, or -1."""
    return _index(hay.find(needle, start))
