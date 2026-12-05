package day03

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

Tile :: enum {
	Empty,
	Tree,
}

is_square :: proc(grid: [dynamic][dynamic]Tile, x, y, size: int) -> bool {
	if grid[y][x] == .Empty {return false}
	if y + size >= len(grid) || grid[y + size][x] == .Empty {return false}
	if x + size >= len(grid) || grid[y][x + size] == .Empty {return false}
	if grid[y + size][x + size] == .Empty {return false}
	return true
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/03", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	str := string(data)
	grid: [dynamic][dynamic]Tile

	for line in strings.split_lines_iterator(&str) {
		x: [dynamic]Tile
		for chr in line {
			append(&x, chr == '#' ? .Tree : .Empty)
		}
		append(&grid, x)
	}

	squares := 0

	for line, y in grid {
		for tile, x in line {
			if tile != .Tree {
				continue
			}
			end := x + 1
			for {
				index, found := slice.linear_search(line[end:], .Tree)
				if !found {
					break
				}
				if is_square(grid, x, y, end + index - x) {
					squares += 1
				}
				end += index + 1
			}
		}
	}

	fmt.println("part 1:", squares)
}
