# Advent of Code in Zig

```sh
./new.sh 1                    # scaffold src/day01.zig + inputs/day01.txt
zig build test                # example tests for every day
zig build test -Dday=1        # just one day
zig build run                 # solve the latest day with your real input
zig build run -Dday=1 -Doptimize=ReleaseFast
```

- Each day lives in `src/dayNN.zig` and exports `part1` / `part2`
  (`fn (std.mem.Allocator, []const u8) !T`). Return any int, or a `[]const u8`.
- Inputs live in `inputs/dayNN.txt` (gitignored) and are embedded at compile time.
- Export `AOC_SESSION=<your session cookie>` and `new.sh` will download the input for you.
- Shared helpers go in `src/util.zig` (`@import("util")`).
